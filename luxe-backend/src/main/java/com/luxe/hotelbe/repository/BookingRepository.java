package com.luxe.hotelbe.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.luxe.hotelbe.entity.Booking;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface BookingRepository extends JpaRepository<Booking, Long> {
    Optional<Booking> findByCode(String code);
    
    List<Booking> findByCheckinDateAndState(LocalDate checkinDate, String state);
    
    List<Booking> findByCheckoutDateAndState(LocalDate checkoutDate, String state);
    
    List<Booking> findByState(String state);
    
    List<Booking> findByCheckinDateBetween(LocalDate startDate, LocalDate endDate);
    
    // Search by code, customer name, or phone
    @Query("SELECT DISTINCT b FROM Booking b " +
           "LEFT JOIN b.customer c " +
           "WHERE b.code LIKE CONCAT('%', :keyword, '%') " +
           "OR LOWER(c.fullName) LIKE LOWER(CONCAT('%', :keyword, '%')) " +
           "OR c.phone LIKE CONCAT('%', :keyword, '%')")
    List<Booking> searchBookings(@Param("keyword") String keyword);
    
    // Find bookings by user ID ordered by created date descending
    // Use LEFT JOIN FETCH to avoid lazy loading issues
    @Query("SELECT DISTINCT b FROM Booking b " +
           "LEFT JOIN FETCH b.roomType " +
           "LEFT JOIN FETCH b.hotel " +
           "LEFT JOIN b.customer c " +
           "LEFT JOIN c.user u " +
           "WHERE u.id = :userId " +
           "ORDER BY b.createdAt DESC")
    List<Booking> findByUserIdOrderByCreatedAtDesc(@Param("userId") Long userId);

    // Find active bookings with eager loaded customer to avoid lazy loading issues
    @Query("SELECT DISTINCT b FROM Booking b " +
           "LEFT JOIN FETCH b.customer " +
           "LEFT JOIN FETCH b.hotel " +
           "WHERE b.state = :state")
    List<Booking> findByStateWithEagerCustomer(@Param("state") String state);
}


