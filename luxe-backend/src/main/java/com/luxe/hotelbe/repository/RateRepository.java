package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Rate;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Repository
public interface RateRepository extends JpaRepository<Rate, Long>{

    @Modifying
    @Query(value = """
        INSERT INTO rates (hotel_id, room_type_id, rate_plan_id, date, price, currency)
        VALUES (:hotelId, :roomTypeId, :ratePlanId, :date, :price, :currency)
        ON CONFLICT (hotel_id, room_type_id, rate_plan_id, date)
        DO UPDATE SET price = EXCLUDED.price, currency = EXCLUDED.currency
    """, nativeQuery = true)
    void upsertRate(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("ratePlanId") Long ratePlanId,
            @Param("date") LocalDate date,
            @Param("price") BigDecimal price,
            @Param("currency") String currency
    );

    @Query("""
        SELECT r FROM Rate r
        WHERE r.hotel.id = :hotelId
          AND r.roomType.id IN :roomTypeIds
          AND r.date BETWEEN :startDate AND :endDate
          AND r.ratePlan.id = :ratePlanId
    """)
    List<Rate> findRatesInRange(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeIds") List<Long> roomTypeIds,
            @Param("ratePlanId") Long ratePlanId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    // Find rates by hotel
    List<Rate> findByHotelId(Long hotelId);
    
    // Find rates by hotel and room type
    List<Rate> findByHotelIdAndRoomTypeId(Long hotelId, Long roomTypeId);
    
    // Find rates by hotel, room type and date range
    List<Rate> findByHotelIdAndRoomTypeIdAndDateBetween(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    // Find specific rate by hotel, room type, rate plan and date
    @Query("""
        SELECT r FROM Rate r
        WHERE r.hotel.id = :hotelId
          AND r.roomType.id = :roomTypeId
          AND r.ratePlan.id = :ratePlanId
          AND r.date = :date
    """)
    java.util.Optional<Rate> findByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("ratePlanId") Long ratePlanId,
            @Param("date") LocalDate date
    );
    
    // Check if rate exists
    boolean existsByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date);

}
