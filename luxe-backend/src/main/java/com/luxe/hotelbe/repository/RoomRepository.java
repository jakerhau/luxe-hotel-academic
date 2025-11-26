package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.constant.State;
import com.luxe.hotelbe.entity.Room;
import com.luxe.hotelbe.entity.RoomType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Repository
public interface RoomRepository extends JpaRepository<Room, Long> {

    List<Room> findByHotelId(Long hotelId);

    Optional<Room> findByIdAndHotelId(Long id, Long hotelId);

    List<Room> findByHotelIdAndState(Long hotelId, State state);

    List<Room> findByHotelIdAndRoomTypeId(Long hotelId, Long roomTypeId);

    List<Room> findByRoomTypeIdAndState(Long roomTypeId, State state);

    Optional<Room> findByRoomTypeAndState(RoomType roomType, State state);
    
    Optional<Room> findByHotelIdAndNumber(Long hotelId, String number);

    Optional<Room> findByNumber(String roomNumber);

    Optional<Room> findByEntryCode(String cardCode);
}
