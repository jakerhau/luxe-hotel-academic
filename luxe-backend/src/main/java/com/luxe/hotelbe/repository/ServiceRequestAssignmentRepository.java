package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.ServiceRequestAssignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ServiceRequestAssignmentRepository extends JpaRepository<ServiceRequestAssignment, Long> {
    List<ServiceRequestAssignment> findByServiceRequestId(Long serviceRequestId);
    
    List<ServiceRequestAssignment> findByStaffUserId(Long staffUserId);
    
    Optional<ServiceRequestAssignment> findByServiceRequestIdAndStaffUserId(Long serviceRequestId, Long staffUserId);
}

