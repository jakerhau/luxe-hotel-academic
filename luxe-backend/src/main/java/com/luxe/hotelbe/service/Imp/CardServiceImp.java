package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.CardService;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.constant.ErrorCode;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * CardServiceImp - Service implementation for card management
 * 
 * This service handles:
 * - Activating cards for bookings
 * - Deactivating cards for checkouts
 * - Revoking lost/stolen cards
 * - Updating card room assignments
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class CardServiceImp implements CardService {

    CardRepository cardRepository;
    CardAssignmentRepository cardAssignmentRepository;
    BookingRepository bookingRepository;
    RoomRepository roomRepository;
    RoomStayRepository roomStayRepository;

    @Override
    @Transactional
    public void activateCardsForBooking(Long bookingId, List<Long> cardIds, Long roomId) {
        if (cardIds == null || cardIds.isEmpty()) {
            return;
        }

        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        Room assignedRoom = null;
        if (roomId != null) {
            assignedRoom = roomRepository.findById(roomId)
                    .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        }

        for (Long cardId : cardIds) {
            Card card = cardRepository.findById(cardId)
                    .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

            // Validate card belongs to same hotel
            if (!card.getHotel().getId().equals(booking.getHotel().getId())) {
                throw new AppException(ErrorCode.BAD_REQUEST);
            }

            // Create CardAssignment
            CardAssignment cardAssignment = new CardAssignment();
            cardAssignment.setHotel(booking.getHotel());
            cardAssignment.setCard(card);
            cardAssignment.setBooking(booking);
            if (assignedRoom != null) {
                cardAssignment.setRoom(assignedRoom);
            }
            cardAssignment.setCustomer(booking.getCustomer());
            cardAssignment.setExpiresAt(LocalDateTime.now().plusDays(
                    (int) java.time.temporal.ChronoUnit.DAYS.between(
                            booking.getCheckinDate(), booking.getCheckoutDate())));
            cardAssignment.setState("ASSIGNED");
            cardAssignment.setNote("Activated during check-in");
            cardAssignmentRepository.save(cardAssignment);

            // Update card state to ACTIVE
            card.setState("ACTIVE");
            cardRepository.save(card);

            log.info("Card {} activated for booking {}", card.getCardCode(), bookingId);
        }
    }

    @Override
    @Transactional
    public void deactivateCardsForBooking(Long bookingId, String note) {
        List<CardAssignment> cardAssignments = cardAssignmentRepository.findByBookingId(bookingId);
        for (CardAssignment cardAssignment : cardAssignments) {
            Card card = cardAssignment.getCard();
            card.setState("INACTIVE");
            cardRepository.save(card);

            cardAssignment.setState("RETURNED");
            cardAssignment.setNote(note);
            cardAssignmentRepository.save(cardAssignment);

            log.info("Card {} deactivated for booking {}", card.getCardCode(), bookingId);
        }
    }

    @Override
    @Transactional
    public void revokeCard(Long bookingId, Long cardId, String reason) {
        CardAssignment cardAssignment = cardAssignmentRepository
                .findByBookingId(bookingId).stream()
                .filter(ca -> ca.getCard().getId().equals(cardId))
                .filter(ca -> "ASSIGNED".equals(ca.getState()))
                .findFirst()
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        Card card = cardAssignment.getCard();
        card.setState("INACTIVE");
        cardRepository.save(card);

        String revokeNote = reason != null ? reason : "Card revoked";
        cardAssignment.setState("REVOKED");
        cardAssignment.setNote(revokeNote);
        cardAssignmentRepository.save(cardAssignment);

        log.info("Card {} revoked for booking {} - Reason: {}", 
                card.getCardCode(), bookingId, revokeNote);
    }

    @Override
    @Transactional
    public void updateCardAssignmentsRoom(Long bookingId, Long newRoomId) {
        Room newRoom = roomRepository.findById(newRoomId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        List<CardAssignment> cardAssignments = cardAssignmentRepository.findByBookingId(bookingId);
        for (CardAssignment cardAssignment : cardAssignments) {
            if ("ASSIGNED".equals(cardAssignment.getState())) {
                cardAssignment.setRoom(newRoom);
                cardAssignmentRepository.save(cardAssignment);
            }
        }

        log.info("Card assignments updated to room {} for booking {}", newRoomId, bookingId);
    }

    @Override
    @Transactional
    public void assignCardToStay(Long stayId, String cardNumber) {
        RoomStay stay = roomStayRepository.findById(stayId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        Booking booking = stay.getBooking();
        Room room = stay.getRoom();
        Long hotelId = booking.getHotel().getId();

        Card card = cardRepository.findByHotelIdAndCardCode(hotelId, cardNumber)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Optional: validate card state/availability
        if (!"ACTIVE".equals(card.getState()) && !"NEW".equals(card.getState())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        CardAssignment assignment = new CardAssignment();
        assignment.setHotel(booking.getHotel());
        assignment.setCard(card);
        assignment.setBooking(booking);
        assignment.setRoom(room);
        assignment.setCustomer(booking.getCustomer());
        assignment.setState("ASSIGNED");
        assignment.setNote("Assigned by room stay API");
        // expiresAt could follow booking checkout
        assignment.setExpiresAt(booking.getCheckoutDate().atStartOfDay());
        cardAssignmentRepository.save(assignment);

        // Mark card active if it was NEW
        card.setState("ACTIVE");
        cardRepository.save(card);
    }
}

