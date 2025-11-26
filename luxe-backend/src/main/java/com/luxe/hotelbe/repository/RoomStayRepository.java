package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.RoomStay;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RoomStayRepository extends JpaRepository<RoomStay, Long> {
    List<RoomStay> findByBookingId(Long bookingId);
}


