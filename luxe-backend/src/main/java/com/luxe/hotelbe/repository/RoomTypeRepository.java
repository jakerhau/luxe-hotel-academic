package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.RoomType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface RoomTypeRepository extends JpaRepository<RoomType, Long> {
    List<RoomType> findByHotelId(Long hotelId);
    List<RoomType> findByHotelIdAndIsActiveTrue(Long hotelId);
    List<RoomType> findByIsActiveTrue();
    List<RoomType> findTop3ByIsActiveTrueOrderByIdDesc();
    Optional<RoomType> findByIdAndHotelId(Long id, Long hotelId);
    Optional<RoomType> findByIdAndHotelIdAndIsActiveTrue(Long id, Long hotelId);
    boolean existsByIdAndHotelId(Long id, Long hotelId);
}
