package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Hold;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface HoldRepository extends JpaRepository<Hold, Long> {
    
    Optional<Hold> findByToken(String token);
    
    @Query("SELECT h FROM Hold h WHERE h.expiresAt < :now")
    List<Hold> findExpiredHolds(@Param("now") LocalDateTime now);
    
    @Query("SELECT h FROM Hold h WHERE h.hotel.id = :hotelId AND h.roomType.id = :roomTypeId " +
           "AND h.checkinDate <= :checkoutDate AND h.checkoutDate >= :checkinDate " +
           "AND h.expiresAt > :now")
    List<Hold> findActiveHoldsForRoomTypeAndDateRange(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("checkinDate") java.time.LocalDate checkinDate,
            @Param("checkoutDate") java.time.LocalDate checkoutDate,
            @Param("now") LocalDateTime now
    );
    
    /**
     * Clear hold_id references in bookings before deleting a hold
     * This prevents foreign key constraint violations
     */
    @Modifying
    @Query("UPDATE Booking b SET b.hold = NULL WHERE b.hold.id = :holdId")
    void clearBookingReferences(@Param("holdId") Long holdId);
}