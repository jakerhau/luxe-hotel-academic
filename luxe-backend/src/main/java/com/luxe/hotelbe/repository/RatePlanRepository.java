package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.RatePlan;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface RatePlanRepository extends JpaRepository<RatePlan, Long> {
    
    List<RatePlan> findByHotelId(Long hotelId);
    
    List<RatePlan> findByHotelIdAndIsActiveTrue(Long hotelId);
    
    Optional<RatePlan> findByHotelIdAndId(Long hotelId, Long id);
    
    Optional<RatePlan> findByHotelIdAndIdAndIsActiveTrue(Long hotelId, Long id);
    
    Optional<RatePlan> findByHotelIdAndCode(Long hotelId, String code);
    
    Optional<RatePlan> findByCode(String code);
    
    boolean existsByCode(String code);
    
    boolean existsByHotelIdAndCode(Long hotelId, String code);
    
    boolean existsByHotelIdAndCodeAndIdNot(Long hotelId, String code, Long id);
    
    boolean existsByIdAndHotelId(Long id, Long hotelId);
}
