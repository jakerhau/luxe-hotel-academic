package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.LookupRoomRequest;
import com.luxe.hotelbe.dto.request.SellServiceRequest;
import com.luxe.hotelbe.dto.response.OutletLookupResponse;
import com.luxe.hotelbe.dto.response.OutletSaleResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.FolioService;
import com.luxe.hotelbe.service.OutletStaffService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * OutletStaffServiceImp - Service implementation for outlet staff operations
 * 
 * This service handles:
 * - Looking up guest information by room number or card code
 * - Selling services (restaurant, spa, laundry, etc.)
 * - Processing payments (cash/card or charge to room)
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class OutletStaffServiceImp implements OutletStaffService {

    FolioService folioService;
    RoomRepository roomRepository;
    BookingRoomRepository bookingRoomRepository;
    CardRepository cardRepository;
    CardAssignmentRepository cardAssignmentRepository;

    @Override
    public OutletLookupResponse lookupRoom(LookupRoomRequest request) {
        // Lookup by room number
        if (request.getRoomNumber() != null && !request.getRoomNumber().isEmpty()) {
            return lookupByRoomNumber(request.getRoomNumber());
        }
        // Lookup by card code
        else if (request.getCardCode() != null && !request.getCardCode().isEmpty()) {
            return lookupByCardCode(request.getCardCode());
        } else {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
    }

    private OutletLookupResponse lookupByRoomNumber(String roomNumber) {
        // We need hotelId - but we don't have it in the request
        // For now, we'll search through all hotels (not ideal but functional)
        List<Room> rooms = roomRepository.findAll().stream()
                .filter(r -> r.getNumber().equalsIgnoreCase(roomNumber))
                .toList();
        
        if (rooms.isEmpty()) {
            throw new AppException(ErrorCode.NOT_FOUND);
        }
        
        Room room = rooms.get(0); // Get first match
        
        // Find booking using this room
        List<BookingRoom> bookingRooms = bookingRoomRepository.findAll().stream()
                .filter(br -> br.getRoom().getId().equals(room.getId()))
                .toList();
        
        if (bookingRooms.isEmpty()) {
            throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
        }
        
        // Get latest booking for this room
        BookingRoom latestBookingRoom = bookingRooms.stream()
                .sorted((br1, br2) -> br2.getBooking().getCreatedAt().compareTo(br1.getBooking().getCreatedAt()))
                .findFirst()
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        
        Booking booking = latestBookingRoom.getBooking();
        
        return buildLookupResponse(booking, room);
    }

    private OutletLookupResponse lookupByCardCode(String cardCode) {
        List<Card> cards = cardRepository.findAll().stream()
                .filter(c -> c.getCardCode().equalsIgnoreCase(cardCode))
                .toList();
        
        if (cards.isEmpty()) {
            throw new AppException(ErrorCode.NOT_FOUND);
        }
        
        Card card = cards.get(0);
        
        // Find active card assignment
        List<CardAssignment> assignments = cardAssignmentRepository.findByCardId(card.getId()).stream()
                .filter(ca -> "ASSIGNED".equals(ca.getState()))
                .toList();
        
        if (assignments.isEmpty()) {
            throw new AppException(ErrorCode.BOOKING_NOT_FOUND);
        }
        
        CardAssignment assignment = assignments.get(0);
        Booking booking = assignment.getBooking();
        Room room = assignment.getRoom();
        
        return buildLookupResponse(booking, room);
    }

    private OutletLookupResponse buildLookupResponse(Booking booking, Room room) {
        // Validate booking is CHECKED_IN
        if (!"CHECKED_IN".equals(booking.getState())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Get folio
        Optional<Folio> folioOpt = folioService.getFolioByBookingId(booking.getId());
        
        OutletLookupResponse.OutletLookupResponseBuilder builder = OutletLookupResponse.builder()
                .bookingId(booking.getId())
                .bookingCode(booking.getCode())
                .customerName(booking.getCustomer() != null ? booking.getCustomer().getFullName() : null)
                .canCharge(folioOpt.isPresent() && "OPEN".equals(folioOpt.get().getState()));
        
        if (room != null) {
            builder.roomNumber(room.getNumber());
            builder.roomTypeName(room.getRoomType().getName());
        }
        
        if (folioOpt.isPresent()) {
            builder.folioId(folioOpt.get().getId());
        }

        return builder.build();
    }

    @Override
    @Transactional
    public OutletSaleResponse sellService(SellServiceRequest request) {
        // Lookup booking
        LookupRoomRequest lookupRequest = LookupRoomRequest.builder()
                .roomNumber(request.getRoomNumber())
                .cardCode(request.getCardCode())
                .build();
        
        OutletLookupResponse lookup = lookupRoom(lookupRequest);
        
        Long bookingId = lookup.getBookingId();
        
        // Process sale
        if (request.getChargeToRoom()) {
            // Charge to room (add to folio)
            if (!lookup.getCanCharge()) {
                throw new AppException(ErrorCode.BAD_REQUEST);
            }
            
            FolioLine folioLine = folioService.addChargeToFolio(
                    bookingId,
                    request.getServiceType() + ": " + request.getDescription(),
                    request.getAmount(),
                    request.getQty()
            );
            
            return OutletSaleResponse.builder()
                    .id(folioLine.getId())
                    .bookingId(bookingId)
                    .folioId(lookup.getFolioId())
                    .serviceType(request.getServiceType())
                    .description(request.getDescription())
                    .amount(request.getAmount())
                    .qty(request.getQty())
                    .chargeToRoom(true)
                    .paymentStatus("CHARGED")
                    .transactionDate(LocalDateTime.now())
                    .build();
        } else {
            // Cash/card payment - just log the transaction
            // For now, we'll also add to folio but mark as paid
            // In a real system, you might have a separate payment tracking
            
            FolioLine folioLine = null;
            if (lookup.getFolioId() != null) {
                try {
                    folioLine = folioService.addChargeToFolio(
                            bookingId,
                            request.getServiceType() + ": " + request.getDescription(),
                            request.getAmount(),
                            request.getQty()
                    );
                } catch (Exception e) {
                    // Folio might be closed, but payment is still processed
                    log.warn("Could not add to folio: {}", e.getMessage());
                }
            }
            
            OutletSaleResponse.OutletSaleResponseBuilder builder = OutletSaleResponse.builder()
                    .bookingId(bookingId)
                    .folioId(lookup.getFolioId())
                    .serviceType(request.getServiceType())
                    .description(request.getDescription())
                    .amount(request.getAmount())
                    .qty(request.getQty())
                    .chargeToRoom(false)
                    .paymentStatus("PAID")
                    .transactionDate(LocalDateTime.now());
            
            if (folioLine != null) {
                builder.id(folioLine.getId());
            }
            
            return builder.build();
        }
    }
}
