package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.InventoryLedger;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface InventoryLedgerRepository extends JpaRepository<InventoryLedger, Long> {
    
    Optional<InventoryLedger> findByHotelIdAndRoomTypeIdAndDate(Long hotelId, Long roomTypeId, LocalDate date);
    
    List<InventoryLedger> findByHotelIdAndRoomTypeIdAndDateBetween(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    @Query("SELECT il FROM InventoryLedger il WHERE il.hotel.id = :hotelId " +
           "AND il.roomType.id IN :roomTypeIds " +
           "AND il.date BETWEEN :startDate AND :endDate")
    List<InventoryLedger> findLedgerInRange(@Param("hotelId") Long hotelId, 
                                          @Param("roomTypeIds") List<Long> roomTypeIds,
                                          @Param("startDate") LocalDate startDate, 
                                          @Param("endDate") LocalDate endDate);

    void deleteByHoldId(Long holdId);
    
    List<InventoryLedger> findByHoldId(Long holdId);
}
