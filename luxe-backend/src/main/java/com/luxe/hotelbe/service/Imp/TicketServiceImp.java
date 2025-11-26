package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.SellTicketRequest;
import com.luxe.hotelbe.dto.response.RedeemTicketResponse;
import com.luxe.hotelbe.dto.response.SellTicketResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.TicketService;
import com.luxe.hotelbe.util.SecurityUtil;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class TicketServiceImp implements TicketService {

    ServiceTicketRepository serviceTicketRepository;
    TicketRedemptionRepository ticketRedemptionRepository;
    UserRepository userRepository;
    HotelServiceRepository hotelServiceRepository;
    CardRepository cardRepository;
    BookingRepository bookingRepository;
    FolioRepository folioRepository;
    FolioLineRepository folioLineRepository;
    RoomRepository roomRepository;
    BookingRoomRepository bookingRoomRepository;

    @Override
    @Transactional
    public SellTicketResponse sellTickets(SellTicketRequest request) {
        log.info("Selling tickets: serviceId={}, qty={}, paymentType={}", 
                request.getServiceId(), request.getQuantity(), request.getPaymentType());

        // 1. Get hotel service
        HotelService hotelService = hotelServiceRepository.findById(request.getServiceId())
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // 2. Calculate total amount
        BigDecimal unitPrice = hotelService.getPrice();
        BigDecimal totalAmount = unitPrice.multiply(BigDecimal.valueOf(request.getQuantity()));

        // 3. Determine booking based on payment type
        Booking booking = null;
        String roomNumber = request.getRoomNumber(); // For CASH payment

        // First priority: use bookingId if provided (already queried on client side)
        if (request.getBookingId() != null) {
            booking = bookingRepository.findById(request.getBookingId())
                    .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        }
        // Otherwise, query by room number (CASH payment)
        else if ("CASH".equalsIgnoreCase(request.getPaymentType())) {
            if (request.getRoomNumber() != null && !request.getRoomNumber().isEmpty()) {
                booking = getActiveBookingByRoomNumber(request.getRoomNumber());
                if (booking == null) {
                    throw new AppException(ErrorCode.NOT_FOUND);
                }
            } else {
                throw new AppException(ErrorCode.NOT_FOUND);
            }
        }
        // Or query by card code (FOLIO payment)
        else if ("FOLIO".equalsIgnoreCase(request.getPaymentType())) {
            if (request.getCardCode() != null) {
                // Find card by card code
                Card card = cardRepository.findByHotelIdAndCardCode(1L, request.getCardCode())
                        .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
                
                // Note: Card doesn't have direct booking reference
                // This is a simplified implementation
                // In production, you'd need to find booking via card's entry code
                throw new AppException(ErrorCode.NOT_FOUND);
            } else {
                throw new AppException(ErrorCode.NOT_FOUND);
            }
        } else {
            throw new AppException(ErrorCode.NOT_FOUND);
        }

        // 4. Create or get folio (for both CASH and FOLIO payment)
        Folio folio = null;
        if (booking != null) {
            // Find existing folio or create new one
            Optional<Folio> existingFolio = folioRepository.findByBookingId(booking.getId());
            if (existingFolio.isPresent()) {
                folio = existingFolio.get();
            } else {
                Folio newFolio = new Folio();
                newFolio.setBooking(booking);
                folio = folioRepository.save(newFolio);
            }
        }

        // 5. Create folio line
        FolioLine folioLine = null;
        if (folio != null) {
            folioLine = new FolioLine();
            folioLine.setFolio(folio);
            folioLine.setLineType("CHARGE");
            folioLine.setDate(LocalDate.now());
            folioLine.setDescription(hotelService.getName() + " x" + request.getQuantity());
            folioLine.setUnitPrice(unitPrice);
            folioLine.setQty(BigDecimal.valueOf(request.getQuantity()));
            
            if ("CASH".equalsIgnoreCase(request.getPaymentType())) {
                // CASH payment - amount paid immediately
                folioLine.setAmount(totalAmount);
            } else {
                // FOLIO payment - charged to room (amount = 0 for unpaid)
                folioLine.setAmount(BigDecimal.ZERO);
            }
            
            folioLine = folioLineRepository.save(folioLine);
        }

        // 6. Create service tickets (QR codes)
        List<String> ticketCodes = new ArrayList<>();
        LocalDateTime now = LocalDateTime.now();
        
        for (int i = 0; i < request.getQuantity(); i++) {
            String qrToken = UUID.randomUUID().toString();
            
            ServiceTicket ticket = new ServiceTicket();
            ticket.setHotelService(hotelService);
            ticket.setBooking(booking);
            ticket.setQrToken(qrToken);
            ticket.setUnit("ticket"); // Unit as string
            ticket.setAllowance(BigDecimal.ONE);
            ticket.setRemaining(BigDecimal.ONE);
            ticket.setState("ACTIVE");
            ticket.setValidFrom(now);
            ticket.setValidTo(now.plusMonths(1)); // Valid for 1 month
            
            serviceTicketRepository.save(ticket);
            ticketCodes.add(qrToken);
        }

        log.info("Created {} tickets for service {}", ticketCodes.size(), hotelService.getName());

        // 7. Build response
        return SellTicketResponse.builder()
                .transactionId(folioLine != null ? folioLine.getId() : null)
                .serviceName(hotelService.getName())
                .quantity(request.getQuantity())
                .unitPrice(unitPrice)
                .totalAmount(totalAmount)
                .paymentType(request.getPaymentType())
                .roomNumber(roomNumber)
                .bookingCode(booking != null ? booking.getCode() : null)
                .ticketCodes(ticketCodes)
                .message("Tickets sold successfully")
                .build();
    }

    @Override
    @Transactional
    public RedeemTicketResponse redeemTicket(String qrToken, String location, String note) {
        // 1. Find ticket by QR token
        ServiceTicket ticket = serviceTicketRepository.findByQrToken(qrToken)
                .orElseThrow(() -> new AppException(ErrorCode.TICKET_NOT_FOUND));

        LocalDateTime now = LocalDateTime.now();

        // 2. Validate ticket
        // Check state
        if (!"ACTIVE".equals(ticket.getState())) {
            if ("USED".equals(ticket.getState())) {
                throw new AppException(ErrorCode.TICKET_ALREADY_USED);
            } else if ("EXPIRED".equals(ticket.getState())) {
                throw new AppException(ErrorCode.TICKET_EXPIRED);
            } else {
                throw new AppException(ErrorCode.TICKET_INVALID);
            }
        }

        // Check remaining balance
        if (ticket.getRemaining().compareTo(java.math.BigDecimal.ONE) < 0) {
            throw new AppException(ErrorCode.TICKET_INSUFFICIENT_BALANCE);
        }

        // Check validity period
        if (ticket.getValidFrom() != null && now.isBefore(ticket.getValidFrom())) {
            throw new AppException(ErrorCode.TICKET_INVALID);
        }

        if (ticket.getValidTo() != null && now.isAfter(ticket.getValidTo())) {
            // Mark ticket as expired
            ticket.setState("EXPIRED");
            serviceTicketRepository.save(ticket);
            throw new AppException(ErrorCode.TICKET_EXPIRED);
        }

        // 3. Get current user (staff)
        User staffUser = null;
        Long currentUserId = SecurityUtil.getCurrentUserId();
        if (currentUserId != null) {
            Optional<User> user = userRepository.findById(currentUserId);
            if (user.isPresent() && user.get().getIsActive()) {
                staffUser = user.get();
            }
        }

        // 4. Create redemption record
        TicketRedemption redemption = new TicketRedemption();
        redemption.setTicket(ticket);
        redemption.setAmount(java.math.BigDecimal.ONE);
        redemption.setLocation(location);
        redemption.setNote(note);
        redemption.setStaffUser(staffUser);
        redemption.setRedeemedAt(now);
        
        TicketRedemption savedRedemption = ticketRedemptionRepository.save(redemption);

        // 5. Update ticket remaining balance
        ticket.setRemaining(ticket.getRemaining().subtract(java.math.BigDecimal.ONE));

        // Check if ticket is fully used
        if (ticket.getRemaining().compareTo(java.math.BigDecimal.ZERO) <= 0) {
            ticket.setState("USED");
        }

        ServiceTicket updatedTicket = serviceTicketRepository.save(ticket);

        log.info("Ticket redeemed: QR={}, Remaining={}, State={}", 
                qrToken, updatedTicket.getRemaining(), updatedTicket.getState());

        // 6. Build response
        return RedeemTicketResponse.builder()
                .redemptionId(savedRedemption.getId())
                .qrToken(ticket.getQrToken())
                .itemType(ticket.getHotelService() != null ? ticket.getHotelService().getName() : "N/A")
                .unit(ticket.getUnit())
                .amount(savedRedemption.getAmount())
                .location(location)
                .note(note)
                .redeemedAt(savedRedemption.getRedeemedAt())
                .status("SUCCESS")
                .remaining(updatedTicket.getRemaining())
                .ticketState(updatedTicket.getState())
                .build();
    }

    // Helper method to find active booking by room number
    private Booking getActiveBookingByRoomNumber(String roomNumber) {
        try {
            log.info("Looking for booking by room number: {}", roomNumber);
            
            // Find room by number
            Optional<Room> roomOpt = roomRepository.findByNumber(roomNumber);
            if (roomOpt.isEmpty()) {
                log.warn("Room not found: {}", roomNumber);
                return null;
            }
            
            Room room = roomOpt.get();
            log.info("Found room: id={}, number={}", room.getId(), room.getNumber());

            // Get all CHECKED_IN bookings with eager customer
            List<Booking> bookings = bookingRepository.findByStateWithEagerCustomer("CHECKED_IN");
            log.info("Found {} CHECKED_IN bookings", bookings.size());

            // Find booking that has this room
            for (Booking booking : bookings) {
                List<BookingRoom> bookingRooms = bookingRoomRepository.findByBookingId(booking.getId());
                log.debug("Booking {} has {} rooms", booking.getId(), bookingRooms.size());
                
                for (BookingRoom br : bookingRooms) {
                    if (br.getRoom().getId().equals(room.getId())) {
                        log.info("Found matching booking: id={}, code={}", booking.getId(), booking.getCode());
                        return booking;
                    }
                }
            }

            log.warn("No CHECKED_IN booking found for room: {}", roomNumber);
            return null;
        } catch (Exception e) {
            log.error("Error finding booking by room number: {}", roomNumber, e);
            return null;
        }
    }
}

