package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.CardAssignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CardAssignmentRepository extends JpaRepository<CardAssignment, Long> {
    List<CardAssignment> findByBookingId(Long bookingId);
    
    List<CardAssignment> findByCardId(Long cardId);
    
    Optional<CardAssignment> findByBookingIdAndState(Long bookingId, String state);
}

