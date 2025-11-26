package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.*;
import com.luxe.hotelbe.util.SecurityUtil;
import org.jetbrains.annotations.NotNull;
import org.springframework.data.repository.Repository;
import org.springframework.stereotype.Service;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import com.luxe.hotelbe.dto.request.BookingRequest;
import com.luxe.hotelbe.dto.request.CheckinRequest;
import com.luxe.hotelbe.dto.request.CheckoutRequest;
import com.luxe.hotelbe.dto.request.RevokeCardRequest;
import com.luxe.hotelbe.dto.request.MoveRoomRequest;
import com.luxe.hotelbe.dto.response.BookingResponse;
import com.luxe.hotelbe.dto.response.BookingListResponse;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.entity.BookingGuest;
import org.springframework.transaction.annotation.Transactional;
    
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * BookingServiceImp - Service implementation for booking management
 * 
 * This service handles:
 * - Booking creation with folio and inventory management
 * - Check-in/Check-out operations with room and card assignment
 * - Search and retrieval of bookings
 * - Room movement and card revocation for in-house guests
 * 
 * Refactored with clean code principles:
 * - Helper methods for complex operations (folio, inventory, cards, rooms)
 * - Validation methods for business rules
 * - Single responsibility principle
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class BookingServiceImp implements BookingService {

    // Repositories
    HoldRepository holdRepository;
    PaymentRepository paymentRepository;
    BookingRepository bookingRepository;
    CustomerRepository customerRepository;
    BookingGuestRepository bookingGuestRepository;
    InventoryLedgerRepository inventoryLedgerRepository;
    UserRepository userRepository;
    RoomRepository roomRepository;
    RoomStayRepository roomStayRepository;
    FolioRepository folioRepository;
    FolioLineRepository folioLineRepository;
    CardRepository cardRepository;
    // Services
    FolioService folioService;
    CardService cardService;
    BookingRoomService bookingRoomService;

    @Override
    @Transactional
    public BookingResponse createBooking(BookingRequest request) {
        Hold hold = holdRepository.findById(request.getHoldId()).orElseThrow(() -> new AppException(ErrorCode.HOLD_NOT_FOUND));
        log.info("Hold: {}", hold);

        Payment payment = paymentRepository.findByOrderInfo(hold.getId().toString()).orElseThrow(() -> new AppException(ErrorCode.PAYMENT_NOT_FOUND));

        // Try to get current user from JWT
        Long currentUserId = SecurityUtil.getCurrentUserId();
        final Optional<User> currentUser = currentUserId != null 
                ? userRepository.findById(currentUserId)
                : Optional.empty();

        Customer customer = customerRepository.findByEmail(request.getGuest().getEmail())
                .orElseGet(() -> {
                    Customer newCus = new Customer();
                    newCus.setEmail(request.getGuest().getEmail());
                    newCus.setFullName(request.getGuest().getFirstName() + " " + request.getGuest().getLastName());
                    newCus.setPhone(request.getGuest().getPhone());
                    // Set user if authenticated
                    currentUser.ifPresent(newCus::setUser);
                    return customerRepository.save(newCus);
                });
        
        // Update user if customer exists but user is not set
        if (customer.getUser() == null && currentUser.isPresent()) {
            customer.setUser(currentUser.get());
            customer = customerRepository.save(customer);
        }
        
        //copy hold to booking
        Booking booking = new Booking();
        booking.setHotel(hold.getHotel());
        booking.setRoomType(hold.getRoomType());
        booking.setRatePlan(hold.getRatePlan());
        booking.setHotelService(hold.getHotelService());
        booking.setCheckinDate(hold.getCheckinDate());
        booking.setCheckoutDate(hold.getCheckoutDate());
        booking.setHold(hold);
        booking.setCurrency("VND");
        booking.setTotalPrice(payment.getAmount());
        booking.setCode("BK-" + System.currentTimeMillis());
        booking.setCustomer(customer);

        bookingRepository.save(booking);

        BookingGuest bookingGuest = new BookingGuest();
        bookingGuest.setBooking(booking);
        bookingGuest.setCustomer(customer);
        bookingGuest.setFullName(customer.getFullName());
        bookingGuest.setRole("BOOKER");
        bookingGuest.setNote(request.getGuest().getNotes());
        bookingGuestRepository.save(bookingGuest);

        hold.setState("CONFIRMED");
        holdRepository.save(hold);

        // Gắn Payment vào Booking
        payment.setBooking(booking);
        paymentRepository.save(payment);

        // Tạo Folio và FolioLine cho thanh toán
        folioService.createFolioForPayment(booking.getId(), payment.getId());

        // Xử lý Inventory Ledger
        processInventoryLedgerForBooking(hold);

        return getBookingResponse(booking, hold, payment);

    }

    @NotNull
    private static BookingResponse getBookingResponse(Booking booking, Hold hold, Payment payment) {
        BookingResponse response = new BookingResponse();
        response.setId(booking.getId());
        response.setCode(booking.getCode());
        
        // Set IDs
        response.setHotelId(hold.getHotel().getId());
        response.setRoomTypeId(hold.getRoomType().getId());
        response.setRatePlanId(hold.getRatePlan().getId());
        
        // Set names
        response.setHotelName(hold.getHotel().getName());
        response.setRoomTypeName(hold.getRoomType().getName());
        response.setRatePlanName(hold.getRatePlan().getName());
        response.setPackageName(hold.getHotelService() != null ? hold.getHotelService().getName() : null);
        
        // Set occupancy from Booking (Hold doesn't have adults/children)
        response.setAdults(booking.getAdults());
        response.setChildren(booking.getChildren());
        
        // Set guest info from customer
        if (booking.getCustomer() != null) {
            response.setGuestName(booking.getCustomer().getFullName());
            response.setGuestPhone(booking.getCustomer().getPhone());
            response.setGuestEmail(booking.getCustomer().getEmail());
        }
        
        response.setQty(hold.getQty());
        response.setTotalPrice(payment.getAmount());
        response.setCheckinDate(hold.getCheckinDate().toString());
        response.setCheckoutDate(hold.getCheckoutDate().toString());
        return response;
    }

    @Override
    @Transactional(readOnly = true)
    public BookingResponse getBookingByCode(String code) {
        Booking booking = bookingRepository.findByCode(code)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        return mapBookingToResponse(booking);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BookingResponse> getArrivals(String date) {
        LocalDate targetDate = (date != null && !date.isEmpty()) 
            ? LocalDate.parse(date) 
            : LocalDate.now();
        List<Booking> arrivals = bookingRepository.findByCheckinDateAndState(targetDate, "RESERVED");
        return arrivals.stream()
                .map(this::mapBookingToResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<BookingResponse> getInHouse() {
        List<Booking> inHouse = bookingRepository.findByState("CHECKED_IN");
        return inHouse.stream()
                .map(this::mapBookingToResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<BookingResponse> getDepartures(String date) {
        LocalDate targetDate = (date != null && !date.isEmpty()) 
            ? LocalDate.parse(date) 
            : LocalDate.now();
        List<Booking> departures = bookingRepository.findByCheckoutDateAndState(targetDate, "CHECKED_IN");
        return departures.stream()
                .map(this::mapBookingToResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public BookingResponse checkin(String bookingCode, CheckinRequest request) {
        System.out.println("=== BOOKING SERVICE DEBUG ===");
        System.out.println("Looking for booking with code/id: [" + bookingCode + "]");
        
        // Try to find by code first
        Booking booking = bookingRepository.findByCode(bookingCode).orElse(null);
        
        // If not found by code, try to parse as ID and find by ID
        if (booking == null) {
            try {
                Long id = Long.parseLong(bookingCode);
                booking = bookingRepository.findById(id).orElse(null);
                System.out.println("Found booking by ID: " + id);
            } catch (NumberFormatException e) {
                System.out.println("Not a valid ID, only tried code lookup");
            }
        } else {
            System.out.println("Found booking by code: " + bookingCode);
        }
        
        if (booking == null) {
            System.out.println("ERROR: Booking not found with code/id: [" + bookingCode + "]");
            throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
        }
        
        System.out.println("Found booking: ID=" + booking.getId() + ", Code=" + booking.getCode());
        
        validateBookingState(booking, "RESERVED");
        
        if (request.getRoomId() != null) {
            bookingRoomService.assignRoomToBooking(booking.getId(), request.getRoomId());
        }
        
        cardService.activateCardsForBooking(booking.getId(), request.getCardIds(), request.getRoomId());
        
        booking.setState("CHECKED_IN");
        booking = bookingRepository.save(booking);

        //Create RoomStay
        RoomStay roomStay = new RoomStay();
        roomStay.setBooking(booking);
        roomStay.setRoom(roomRepository.findById(request.getRoomId()).orElseThrow(() 
        -> new AppException(ErrorCode.NOT_FOUND)));
        roomStay.setDate(booking.getCheckinDate());
        roomStayRepository.save(roomStay);
        
        return mapBookingToResponse(booking);
    }

    @Override
    @Transactional
    public BookingResponse checkout(String bookingCode, CheckoutRequest request) {
        // Try to find by code first
        Booking booking = bookingRepository.findByCode(bookingCode).orElse(null);
        
        // If not found by code, try to parse as ID and find by ID
        if (booking == null) {
            try {
                Long id = Long.parseLong(bookingCode);
                booking = bookingRepository.findById(id).orElse(null);
            } catch (NumberFormatException e) {
                // Not a valid ID, only tried code lookup
            }
        }
        
        if (booking == null) {
            throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
        }
        
        validateBookingState(booking, "CHECKED_IN");
        
        final Long bookingId = booking.getId();
        
        // Close folio if exists
        folioService.getFolioByBookingId(bookingId)
                .ifPresent(folio -> folioService.closeFolio(bookingId));
        
        bookingRoomService.releaseRoomsForBooking(bookingId);
        
        String note = request.getNote() != null ? request.getNote() : "Returned during checkout";
        cardService.deactivateCardsForBooking(bookingId, note);
        
        booking.setState("CHECKED_OUT");
        booking = bookingRepository.save(booking);
        
        return mapBookingToResponse(booking);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BookingResponse> getAllBookings() {
        List<Booking> bookings = bookingRepository.findAll();
        return bookings.stream()
                .map(this::mapBookingToResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<BookingResponse> searchBookings(String keyword) {
        List<Booking> bookings = bookingRepository.searchBookings(keyword);
        return bookings.stream()
                .map(this::mapBookingToResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public BookingResponse revokeCard(String bookingCode, RevokeCardRequest request) {
        Booking booking = bookingRepository.findByCode(bookingCode)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        
        validateBookingState(booking, "CHECKED_IN");
        
        cardService.revokeCard(booking.getId(), request.getCardId(), request.getReason());
        
        return mapBookingToResponse(booking);
    }

    @Override
    @Transactional
    public BookingResponse moveRoom(String bookingCode, MoveRoomRequest request) {
        Booking booking = bookingRepository.findByCode(bookingCode)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        
        validateBookingState(booking, "CHECKED_IN");
        
        bookingRoomService.moveBookingRoom(booking.getId(), request.getFromRoomId(), request.getToRoomId());
        cardService.updateCardAssignmentsRoom(booking.getId(), request.getToRoomId());
        
        log.info("Room moved from {} to {} for booking {} - Reason: {}", 
                request.getFromRoomId(), request.getToRoomId(), bookingCode, request.getReason());
        
        return mapBookingToResponse(booking);
    }

    // ==================== Helper Methods ====================

    /**
     * Xử lý Inventory Ledger khi tạo booking
     */
    private void processInventoryLedgerForBooking(Hold hold) {
        List<InventoryLedger> holdLedgers = inventoryLedgerRepository.findByHoldId(hold.getId());
        
        LocalDate date = hold.getCheckinDate();
        while (!date.isAfter(hold.getCheckoutDate().minusDays(1))) {
            final LocalDate currentDate = date;
            InventoryLedger existingLedger = holdLedgers.stream()
                    .filter(ledger -> ledger.getDate().equals(currentDate))
                    .findFirst()
                    .orElse(null);

            if (existingLedger != null && existingLedger.getHoldDelta() > 0) {
                existingLedger.setHoldDelta(-1);
                existingLedger.setBookDelta(+1);
                inventoryLedgerRepository.save(existingLedger);
            } else {
                log.warn("Hold {} không có ledger cho ngày {}, bỏ qua hoàn tác giữ chỗ", hold.getId(), date);
            }
            date = date.plusDays(1);
        }
    }

    /**
     * Validate booking state
     */
    private void validateBookingState(Booking booking, String expectedState) {
        if (!expectedState.equals(booking.getState())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
    }

    private BookingResponse mapBookingToResponse(Booking booking) {
        BookingResponse response = new BookingResponse();
        response.setId(booking.getId());
        response.setCode(booking.getCode());
        
        // Set IDs
        response.setHotelId(booking.getHotel().getId());
        response.setRoomTypeId(booking.getRoomType() != null ? booking.getRoomType().getId() : null);
        response.setRatePlanId(booking.getRatePlan() != null ? booking.getRatePlan().getId() : null);
        
        // Set names
        response.setHotelName(booking.getHotel().getName());
        response.setHotelContactPhone(booking.getHotel().getContactPhone());
        response.setHotelContactEmail(booking.getHotel().getContactEmail());
        response.setRoomTypeName(booking.getRoomType() != null ? booking.getRoomType().getName() : null);
        response.setRatePlanName(booking.getRatePlan() != null ? booking.getRatePlan().getName() : null);
        response.setPackageName(booking.getHotelService() != null ? booking.getHotelService().getName() : null);
        
        // Set occupancy from Booking (Hold doesn't have adults/children)
        response.setAdults(booking.getAdults());
        response.setChildren(booking.getChildren());
        
        // Set guest info from Customer
        if (booking.getCustomer() != null) {
            response.setGuestName(booking.getCustomer().getFullName());
            response.setGuestPhone(booking.getCustomer().getPhone());
            response.setGuestEmail(booking.getCustomer().getEmail());
        }
        
        response.setQty(booking.getHold() != null ? booking.getHold().getQty() : null);
        response.setTotalPrice(booking.getTotalPrice());
        response.setCheckinDate(booking.getCheckinDate().toString());
        response.setCheckoutDate(booking.getCheckoutDate().toString());
        response.setState(booking.getState());
        response.setCurrency(booking.getCurrency());
        
        // Add service info if exists
        if (booking.getHotelService() != null) {
            BookingResponse.HotelServiceInfo serviceInfo = new BookingResponse.HotelServiceInfo();
            serviceInfo.setId(booking.getHotelService().getId());
            serviceInfo.setName(booking.getHotelService().getName());
            serviceInfo.setDescription(booking.getHotelService().getDescription());
            serviceInfo.setCoverImage(booking.getHotelService().getCoverImage());
            serviceInfo.setPrice(booking.getHotelService().getPrice());
            serviceInfo.setCategory(booking.getHotelService().getStatus()); // Use status as category
            response.setService(serviceInfo);
        }
        
        return response;
    }
    
    @Override
    public List<BookingListResponse> getBookingsByUserId(Long userId) {
        List<Booking> bookings = bookingRepository.findByUserIdOrderByCreatedAtDesc(userId);
        
        return bookings.stream()
                .map(this::mapBookingToListResponse)
                .collect(Collectors.toList());
    }
    
    private BookingListResponse mapBookingToListResponse(Booking booking) {
        // Calculate number of nights
        long nights = ChronoUnit.DAYS.between(booking.getCheckinDate(), booking.getCheckoutDate());
        
        // Get number of guests from booking_guests table
        int numberOfGuests = bookingGuestRepository.findByBookingId(booking.getId()).size();
        if (numberOfGuests == 0) {
            numberOfGuests = 1; // Default to 1 if no guests found
        }
        
        // Determine payment status from booking state
        String paymentStatus;
        switch (booking.getState()) {
            case "CONFIRMED":
                paymentStatus = "PAID";
                break;
            case "IN_HOUSE":
                paymentStatus = "PAID";
                break;
            case "CHECKED_OUT":
                paymentStatus = "COMPLETED";
                break;
            case "CANCELLED":
                paymentStatus = "REFUNDED";
                break;
            default:
                paymentStatus = "PENDING";
        }
        
        return BookingListResponse.builder()
                .id(booking.getId())
                .bookingCode(booking.getCode())
                .status(booking.getState())
                .roomTypeName(booking.getRoomType() != null ? booking.getRoomType().getName() : "N/A")
                .roomTypeCode(booking.getRoomType() != null ? booking.getRoomType().getCode() : "N/A")
                .hotelName(booking.getHotel() != null ? booking.getHotel().getName() : "N/A")
                .checkInDate(booking.getCheckinDate())
                .checkOutDate(booking.getCheckoutDate())
                .numberOfNights((int) nights)
                .numberOfGuests(numberOfGuests)
                .totalAmount(booking.getTotalPrice() != null ? booking.getTotalPrice().doubleValue() : 0.0)
                .paymentStatus(paymentStatus)
                .createdAt(booking.getCreatedAt())
                .build();
    }
    
    @Override
    @Transactional(readOnly = true)
    public com.luxe.hotelbe.dto.response.BookingDetailsResponse getBookingDetailsByCode(String code) {
        Booking booking = bookingRepository.findByCode(code)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        
        // Calculate number of nights
        long nights = ChronoUnit.DAYS.between(booking.getCheckinDate(), booking.getCheckoutDate());
        
        // Get guests
        List<com.luxe.hotelbe.dto.response.BookingDetailsResponse.GuestInfo> guests = bookingGuestRepository
                .findByBookingId(booking.getId())
                .stream()
                .map(guest -> com.luxe.hotelbe.dto.response.BookingDetailsResponse.GuestInfo.builder()
                        .id(guest.getId())
                        .fullName(guest.getFullName())
                        .role(guest.getRole())
                        .note(guest.getNote())
                        .build())
                .collect(Collectors.toList());
        
        // Get folio lines (charges/payments)
        List<com.luxe.hotelbe.dto.response.BookingDetailsResponse.FolioLineInfo> folioLines = folioRepository
                .findByBookingId(booking.getId())
                .map(folio -> folioLineRepository.findByFolioId(folio.getId())
                        .stream()
                        .map(line -> com.luxe.hotelbe.dto.response.BookingDetailsResponse.FolioLineInfo.builder()
                                .id(line.getId())
                                .lineType(line.getLineType())
                                .date(line.getDate())
                                .description(line.getDescription())
                                .quantity(line.getQty())
                                .unitPrice(line.getUnitPrice())
                                .amount(line.getAmount())
                                .build())
                        .collect(Collectors.toList()))
                .orElse(List.of());
        
        // Get assigned room number
        String assignedRoomNumber = roomStayRepository.findByBookingId(booking.getId())
                .stream()
                .filter(stay -> stay.getRoom() != null)
                .map(stay -> stay.getRoom().getNumber())
                .findFirst()
                .orElse(null);
        
        // Build room info
        com.luxe.hotelbe.dto.response.BookingDetailsResponse.RoomInfo roomInfo = null;
        if (booking.getRoomType() != null) {
            RoomType roomType = booking.getRoomType();
            // Calculate price per night from total price
            java.math.BigDecimal pricePerNight = nights > 0 
                    ? booking.getTotalPrice().divide(java.math.BigDecimal.valueOf(nights), 2, java.math.RoundingMode.HALF_UP)
                    : booking.getTotalPrice();
            
            roomInfo = com.luxe.hotelbe.dto.response.BookingDetailsResponse.RoomInfo.builder()
                    .id(roomType.getId())
                    .name(roomType.getName())
                    .code(roomType.getCode())
                    .capacity(roomType.getCapacity())
                    .pricePerNight(pricePerNight)
                    .coverImage(roomType.getCoverImage())
                    .amenities(roomType.getAmenities() != null ? roomType.getAmenities() : List.of())
                    .build();
        }
        
        // Build hotel info
        com.luxe.hotelbe.dto.response.BookingDetailsResponse.HotelInfo hotelInfo = null;
        if (booking.getHotel() != null) {
            Hotel hotel = booking.getHotel();
            hotelInfo = com.luxe.hotelbe.dto.response.BookingDetailsResponse.HotelInfo.builder()
                    .id(hotel.getId())
                    .name(hotel.getName())
                    .address(hotel.getAddress())
                    .city(hotel.getCity())
                    .contactPhone(hotel.getContactPhone())
                    .contactEmail(hotel.getContactEmail())
                    .build();
        }
        
        // Build service info
        com.luxe.hotelbe.dto.response.BookingDetailsResponse.ServiceInfo serviceInfo = null;
        if (booking.getHotelService() != null) {
            com.luxe.hotelbe.entity.HotelService service = booking.getHotelService();
            serviceInfo = com.luxe.hotelbe.dto.response.BookingDetailsResponse.ServiceInfo.builder()
                    .id(service.getId())
                    .name(service.getName())
                    .description(service.getDescription())
                    .price(service.getPrice())
                    .category(service.getStatus())
                    .coverImage(service.getCoverImage())
                    .build();
        }
        
        // Build response
        return com.luxe.hotelbe.dto.response.BookingDetailsResponse.builder()
                .id(booking.getId())
                .bookingCode(booking.getCode())
                .status(booking.getState())
                .checkInDate(booking.getCheckinDate())
                .checkOutDate(booking.getCheckoutDate())
                .numberOfNights((int) nights)
                .totalAmount(booking.getTotalPrice())
                .currency(booking.getCurrency())
                .createdAt(booking.getCreatedAt() != null ? booking.getCreatedAt().toString() : null)
                .room(roomInfo)
                .hotel(hotelInfo)
                .guests(guests)
                .folioLines(folioLines)
                .assignedRoomNumber(assignedRoomNumber)
                .service(serviceInfo)
                .build();
    }

    // ========================
    // Outlet/Ticket endpoints
    // ========================

    @Override
    public BookingResponse getActiveBookingByRoomNumber(String roomNumber) {
        log.info("Querying active booking by room number: {}", roomNumber);
        
//        // Get today's RoomStay for this room number
//        LocalDate today = LocalDate.now();
//
//        // Better approach: query through room first
//        // But RoomRepository doesn't expose this easily, so we'll filter in code
//        for (RoomStay stay : roomStayRepository.findAll()) {
//            if (stay.getRoom().getNumber().equals(roomNumber)
////                && stay.getDate().equals(today)
//                && stay.getBooking().getState().equals("CHECKED_IN")) {
//
//                log.info("Found active booking for room {}: {}", roomNumber, stay.getBooking().getCode());
//                return toBookingResponse(stay.getBooking());
//            }
//        }

        // Get Room by number
        Optional<Room> roomOpt = roomRepository.findByNumber(roomNumber);
        if (roomOpt.isEmpty()) {
            log.warn("Room not found: {}", roomNumber);
            throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
        }
        Room room = roomOpt.get();

        // Get all current booking with eager loaded customer
        List<Booking> bookings = bookingRepository.findByStateWithEagerCustomer("CHECKED_IN");
        for (Booking booking : bookings) {
            // Check if this booking has this room assigned in BookingRoom
            boolean hasRoom = bookingRoomService.getBookingRoomResponses(booking.getId()).stream()
                    .anyMatch(br -> br.getRoomTypeId().equals(room.getId()));
            if (hasRoom) {
                log.info("Found active booking for room {}: {}", roomNumber, booking.getCode());
                return toBookingResponse(booking);
            }
        }
        
        log.warn("No active booking found for room: {}", roomNumber);
        throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
    }

    @Override
    public BookingResponse getActiveBookingByCardCode(String cardCode) {
        log.info("Querying active booking by card code: {}", cardCode);
        
        // Get card from card code
        Card card = cardRepository.findByCardCode(cardCode)
                .orElseThrow(() -> {
                    log.warn("Card not found: {}", cardCode);
                    return new AppException(ErrorCode.BOOKING_NOT_FOUND);
                });

        // Get room by entry code
        Room room = roomRepository.findByEntryCode(card.getEntryCode())
                .orElseThrow(() -> {
                    log.warn("Room not found for card code: {}", cardCode);
                    return new AppException(ErrorCode.BOOKING_NOT_FOUND);
                });

        return getActiveBookingByRoomNumber(room.getNumber());
    }

    /**
     * Helper method to convert Booking to BookingResponse
     * Used by ticket-related endpoints
     */
    private BookingResponse toBookingResponse(Booking booking) {
        BookingResponse response = new BookingResponse();
        response.setId(booking.getId());
        response.setCode(booking.getCode());
        response.setState(booking.getState());
        response.setCheckinDate(booking.getCheckinDate() != null ? booking.getCheckinDate().toString() : null);
        response.setCheckoutDate(booking.getCheckoutDate() != null ? booking.getCheckoutDate().toString() : null);
        response.setTotalPrice(booking.getTotalPrice());
        response.setCurrency(booking.getCurrency());
        
        // Get guest info from customer if available
        if (booking.getCustomer() != null) {
            response.setGuestName(booking.getCustomer().getFullName());
            response.setGuestPhone(booking.getCustomer().getPhone());
            response.setGuestEmail(booking.getCustomer().getEmail());
        }
        
        return response;
    }
}