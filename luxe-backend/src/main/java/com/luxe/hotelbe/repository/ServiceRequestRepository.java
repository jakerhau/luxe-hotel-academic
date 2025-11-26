package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.ServiceRequest;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ServiceRequestRepository extends JpaRepository<ServiceRequest, Long> {
    List<ServiceRequest> findByBookingId(Long bookingId);
    
    List<ServiceRequest> findByState(String state);
    
    List<ServiceRequest> findByCategory(String category);
    
    Optional<ServiceRequest> findByBookingIdAndId(Long bookingId, Long id);
}

