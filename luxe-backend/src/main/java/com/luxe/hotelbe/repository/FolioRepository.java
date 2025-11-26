package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Folio;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface FolioRepository extends JpaRepository<Folio, Long> {
    Optional<Folio> findByBookingId(Long bookingId);
}

