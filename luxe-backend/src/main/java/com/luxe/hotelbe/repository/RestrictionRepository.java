package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Restriction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface RestrictionRepository extends JpaRepository<Restriction, Long> {
    List<Restriction> findByHotelId(Long hotelId);


    Optional<Restriction> findByIdAndHotelId(Long restrictionId, Long hotelId);

    @Modifying
    @Query(value = """
        INSERT INTO restrictions (hotel_id, room_type_id, date, scope, min_los, max_los, cta, ctd)
        VALUES (:hotelId, :roomTypeId, :date, :scope, :minLos, :maxLos, :cta, :ctd)
        ON CONFLICT (hotel_id, room_type_id, date, scope)
        DO UPDATE SET
          min_los = EXCLUDED.min_los,
          max_los = EXCLUDED.max_los,
          cta = EXCLUDED.cta,
          ctd = EXCLUDED.ctd
    """, nativeQuery = true)
    void upsertRestriction(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("date") LocalDate date,
            @Param("scope") String scope,
            @Param("minLos") Integer minLos,
            @Param("maxLos") Integer maxLos,
            @Param("cta") Boolean cta,
            @Param("ctd") Boolean ctd
    );

    @Query("""
        SELECT rs FROM Restriction rs
        WHERE rs.hotel.id = :hotelId
          AND rs.roomType.id IN :roomTypeIds
          AND rs.date BETWEEN :startDate AND :endDate
          AND rs.scope = :scope
    """)
    List<Restriction> findRestrictionsInRange(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeIds") List<Long> roomTypeIds,
            @Param("scope") String scope,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    // Find restrictions by hotel and room type
    List<Restriction> findByHotelIdAndRoomTypeId(Long hotelId, Long roomTypeId);
    
    // Find restrictions by hotel, room type and date range
    List<Restriction> findByHotelIdAndRoomTypeIdAndDateBetween(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    // Find specific restriction by hotel, room type, date and scope
    @Query("""
        SELECT rs FROM Restriction rs
        WHERE rs.hotel.id = :hotelId
          AND rs.roomType.id = :roomTypeId
          AND rs.date = :date
          AND rs.scope = :scope
    """)
    java.util.Optional<Restriction> findByHotelIdAndRoomTypeIdAndDateAndScope(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("date") LocalDate date,
            @Param("scope") String scope
    );
    
    // Check if restriction exists
    boolean existsByHotelIdAndRoomTypeIdAndDateAndScope(Long hotelId, Long roomTypeId, LocalDate date, String scope);
}
