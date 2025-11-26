package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Inventory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;


@Repository
public interface InventoryRepository extends JpaRepository<Inventory, Long> {

    Optional<Inventory> findByIdAndHotelId(Long inventoryId, Long hotelId);

    List<Inventory> findByHotelId(Long hotelId);

    @Modifying
    @Query(value = """
        INSERT INTO inventory (hotel_id, room_type_id, date, allotment)
        VALUES (:hotelId, :roomTypeId, :date, :allotment)
        ON CONFLICT (hotel_id, room_type_id, date)
        DO UPDATE SET allotment = EXCLUDED.allotment
    """, nativeQuery = true)
    void upsertInventory(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("date") LocalDate date,
            @Param("allotment") Integer allotment
    );

    @Query("""
        SELECT i FROM Inventory i
        WHERE i.hotel.id = :hotelId
          AND i.roomType.id IN :roomTypeIds
          AND i.date BETWEEN :startDate AND :endDate
    """)
    List<Inventory> findInventoryInRange(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeIds") List<Long> roomTypeIds,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    // Find inventory by hotel and room type
    List<Inventory> findByHotelIdAndRoomTypeId(Long hotelId, Long roomTypeId);
    
    // Find inventory by hotel, room type and date range
    List<Inventory> findByHotelIdAndRoomTypeIdAndDateBetween(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    // Find specific inventory by hotel, room type and date
    @Query("""
        SELECT i FROM Inventory i
        WHERE i.hotel.id = :hotelId
          AND i.roomType.id = :roomTypeId
          AND i.date = :date
    """)
    java.util.Optional<Inventory> findByHotelIdAndRoomTypeIdAndDate(
            @Param("hotelId") Long hotelId,
            @Param("roomTypeId") Long roomTypeId,
            @Param("date") LocalDate date
    );
    
    // Check if inventory exists
    boolean existsByHotelIdAndRoomTypeIdAndDate(Long hotelId, Long roomTypeId, LocalDate date);
}
