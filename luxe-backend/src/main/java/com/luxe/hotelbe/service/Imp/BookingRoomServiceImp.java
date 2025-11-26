package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.BookingRoomService;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.constant.State;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.mapper.RoomMapper;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * BookingRoomServiceImp - Service implementation for booking-room assignments
 * 
 * This service handles:
 * - Assigning rooms to bookings
 * - Releasing rooms from bookings
 * - Managing room state changes
 * - Validating room assignments
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class BookingRoomServiceImp implements BookingRoomService {

    BookingRoomRepository bookingRoomRepository;
    BookingRepository bookingRepository;
    RoomRepository roomRepository;
    RoomMapper roomMapper;

    @Override
    @Transactional
    public BookingRoom assignRoomToBooking(Long bookingId, Long roomId) {
        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        Room room = roomRepository.findById(roomId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Validate room belongs to same hotel
        if (!room.getHotel().getId().equals(booking.getHotel().getId())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Validate room is available
        if (room.getState() != State.AVAILABLE) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Create BookingRoom assignment
        BookingRoom bookingRoom = new BookingRoom();
        bookingRoom.setBooking(booking);
        bookingRoom.setRoom(room);
        bookingRoom.setGuests(booking.getAdults() + booking.getChildren());
        bookingRoomRepository.save(bookingRoom);

        // Update room state to OCCUPIED
        room.setState(State.OCCUPIED);
        roomRepository.save(room);

        log.info("Room {} assigned to booking {}", room.getNumber(), bookingId);

        return bookingRoom;
    }

    @Override
    @Transactional
    public void releaseRoomsForBooking(Long bookingId) {
        List<BookingRoom> assignedRooms = bookingRoomRepository.findByBookingId(bookingId);

        for (BookingRoom bookingRoom : assignedRooms) {
            Room room = bookingRoom.getRoom();
            // After checkout, room becomes DIRTY and needs cleaning
            room.setState(State.DIRTY);
            roomRepository.save(room);
            log.info("Room {} released from booking {} - status: DIRTY", room.getNumber(), bookingId);
        }
    }

    @Override
    @Transactional
    public void updateRoomState(Room room, String newState) {
        if ("AVAILABLE".equals(newState)) {
            room.setState(State.AVAILABLE);
        } else if ("OCCUPIED".equals(newState)) {
            room.setState(State.OCCUPIED);
        } else if ("OOO".equals(newState)) {
            room.setState(State.OOO);
        } else if ("OOS".equals(newState)) {
            room.setState(State.OOS);
        } else if ("DIRTY".equals(newState)) {
            room.setState(State.DIRTY);
        } else if ("CLEAN".equals(newState)) {
            room.setState(State.CLEAN);
        } else {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        roomRepository.save(room);
    }

    @Override
    public void validateRoomBelongsToBooking(Room room, Long bookingId) {
        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        if (!room.getHotel().getId().equals(booking.getHotel().getId())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
    }

    @Override
    public List<BookingRoom> getBookingRooms(Long bookingId) {
        return bookingRoomRepository.findByBookingId(bookingId);
    }

    @Override
    public List<RoomResponse> getBookingRoomResponses(Long bookingId) {
        // Use JOIN FETCH query to avoid lazy loading issue
        List<BookingRoom> bookingRooms = bookingRoomRepository.findByBookingIdWithRoom(bookingId);
        return bookingRooms.stream()
                .map(br -> roomMapper.toRoomResponse(br.getRoom()))
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public BookingRoom moveBookingRoom(Long bookingId, Long fromRoomId, Long toRoomId) {
        // Validate booking exists
        bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        Room fromRoom = roomRepository.findById(fromRoomId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        validateRoomBelongsToBooking(fromRoom, bookingId);

        Room toRoom = roomRepository.findById(toRoomId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        validateRoomBelongsToBooking(toRoom, bookingId);

        if (toRoom.getState() != State.AVAILABLE) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        BookingRoom currentBookingRoom = bookingRoomRepository.findByBookingId(bookingId).stream()
                .filter(br -> br.getRoom().getId().equals(fromRoomId))
                .findFirst()
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Update from room to AVAILABLE
        fromRoom.setState(State.AVAILABLE);
        roomRepository.save(fromRoom);

        // Update to room to OCCUPIED
        toRoom.setState(State.OCCUPIED);
        roomRepository.save(toRoom);

        // Update BookingRoom to new room
        currentBookingRoom.setRoom(toRoom);
        bookingRoomRepository.save(currentBookingRoom);

        log.info("Room moved from {} to {} for booking {}", fromRoom.getNumber(), toRoom.getNumber(), bookingId);

        return currentBookingRoom;
    }
}

