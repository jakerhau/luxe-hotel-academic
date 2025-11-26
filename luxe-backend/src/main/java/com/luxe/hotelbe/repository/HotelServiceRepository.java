package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.HotelService;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface HotelServiceRepository extends JpaRepository<HotelService, Long> {
    
    /**
     * Find all active services by hotel ID
     */
    @Query("SELECT hs FROM HotelService hs WHERE hs.hotel.id = :hotelId AND hs.isActive = true")
    List<HotelService> findByHotelIdAndIsActiveTrue(@Param("hotelId") Long hotelId);
    
    /**
     * Find service by ID and hotel ID (active only)
     */
    @Query("SELECT hs FROM HotelService hs WHERE hs.id = :id AND hs.hotel.id = :hotelId AND hs.isActive = true")
    Optional<HotelService> findByIdAndHotelIdAndIsActiveTrue(@Param("id") Long id, @Param("hotelId") Long hotelId);
    
    /**
     * Find all services by status
     */
    @Query("SELECT hs FROM HotelService hs WHERE hs.hotel.id = :hotelId AND hs.status = :status AND hs.isActive = true")
    List<HotelService> findByHotelIdAndStatus(@Param("hotelId") Long hotelId, @Param("status") String status);
    
    /**
     * Count active services by hotel
     */
    @Query("SELECT COUNT(hs) FROM HotelService hs WHERE hs.hotel.id = :hotelId AND hs.isActive = true")
    Long countByHotelIdAndIsActiveTrue(@Param("hotelId") Long hotelId);
}
