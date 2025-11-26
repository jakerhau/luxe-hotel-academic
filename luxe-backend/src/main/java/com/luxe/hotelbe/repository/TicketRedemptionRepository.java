package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.TicketRedemption;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TicketRedemptionRepository extends JpaRepository<TicketRedemption, Long> {
    List<TicketRedemption> findByTicketId(Long ticketId);
}

