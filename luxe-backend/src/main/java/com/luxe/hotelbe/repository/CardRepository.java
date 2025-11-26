package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Card;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CardRepository extends JpaRepository<Card, Long> {
    Optional<Card> findByHotelIdAndCardCode(Long hotelId, String cardCode);

    Optional<Card> findByCardCode(String cardCode);
    
    List<Card> findByHotelIdAndState(Long hotelId, String state);
    
    List<Card> findByHotelId(Long hotelId);
    
    List<Card> findByHotelIdAndEntryCode(Long hotelId, String entryCode);

}

