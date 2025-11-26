package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.BookingRoom;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface BookingRoomRepository extends JpaRepository<BookingRoom, Long> {
    List<BookingRoom> findByBookingId(Long bookingId);
    
    @Query("SELECT br FROM BookingRoom br " +
           "JOIN FETCH br.room r " +
           "JOIN FETCH r.roomType " +
           "JOIN FETCH r.hotel " +
           "WHERE br.booking.id = :bookingId")
    List<BookingRoom> findByBookingIdWithRoom(@Param("bookingId") Long bookingId);
    
    @Query("SELECT br FROM BookingRoom br JOIN br.booking b " +
           "WHERE b.hotel.id = :hotelId " +
           "AND b.checkinDate <= :date " +
           "AND b.checkoutDate > :date " +
           "AND b.state IN ('RESERVED', 'CHECKED_IN')")
    List<BookingRoom> findOccupiedRoomsForHotelOnDate(@Param("hotelId") Long hotelId, @Param("date") LocalDate date);
}
