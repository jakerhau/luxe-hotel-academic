package com.luxe.hotelbe.service;

import com.luxe.hotelbe.entity.BookingRoom;
import com.luxe.hotelbe.entity.Room;
import com.luxe.hotelbe.dto.response.RoomResponse;

import java.util.List;

public interface BookingRoomService {
    /**
     * Gán phòng cho booking
     */
    BookingRoom assignRoomToBooking(Long bookingId, Long roomId);

    /**
     * Giải phóng các phòng được gán cho booking
     */
    void releaseRoomsForBooking(Long bookingId);

    /**
     * Cập nhật trạng thái phòng
     */
    void updateRoomState(Room room, String newState);

    /**
     * Validate phòng thuộc cùng khách sạn với booking
     */
    void validateRoomBelongsToBooking(Room room, Long bookingId);

    /**
     * Lấy BookingRoom theo booking ID
     */
    List<BookingRoom> getBookingRooms(Long bookingId);

    /**
     * Lấy RoomResponse theo booking ID (for API response)
     */
    List<RoomResponse> getBookingRoomResponses(Long bookingId);

    /**
     * Di chuyển booking từ phòng này sang phòng khác
     */
    BookingRoom moveBookingRoom(Long bookingId, Long fromRoomId, Long toRoomId);
}

