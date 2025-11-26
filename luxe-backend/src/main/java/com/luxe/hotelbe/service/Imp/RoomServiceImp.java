package com.luxe.hotelbe.service.Imp;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;


import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Room;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import org.springframework.stereotype.Service;

import com.luxe.hotelbe.dto.request.CreateRoomRequest;
import com.luxe.hotelbe.dto.request.UpdateRoomRequest;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.constant.State;
import com.luxe.hotelbe.mapper.RoomMapper;
import com.luxe.hotelbe.repository.RoomRepository;
import com.luxe.hotelbe.service.RoomService;

import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.transaction.annotation.Transactional;


@Service
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@RequiredArgsConstructor
public class RoomServiceImp implements RoomService {

    RoomRepository roomRepository;
    RoomMapper roomMapper;
    RoomTypeRepository roomTypeRepository;
    HotelRepository hotelRepository;

    @Override
    @Transactional(readOnly = true)
    public List<RoomResponse> getAllRooms(Long hotelId) {
        return roomRepository.findByHotelId(hotelId).stream()
        .map(roomMapper::toRoomResponse)
        .toList();

    }

    @Override
    @Transactional(readOnly = true)
    public RoomResponse getRoomById(Long hotelId, Long id) {
        return roomRepository.findByIdAndHotelId(id, hotelId)
        .map(roomMapper::toRoomResponse)
        .orElse(null);
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomResponse> getRoomsByRoomTypeId(Long hotelId, Long roomTypeId) {
        return roomRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId)
                .stream().map(roomMapper::toRoomResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomResponse> getAvailableRooms(Long hotelId) {
        return roomRepository.findByHotelIdAndState(hotelId, State.AVAILABLE)
        .stream().map(roomMapper::toRoomResponse)
        .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomResponse> getAvailableRoomsForCheckIn(Long roomTypeId, LocalDate date) {
        // Get all rooms of this room type that are AVAILABLE
        // For now, we'll just get all AVAILABLE rooms of the room type
        // In a more advanced system, you'd check bookings for the specific date
        
        List<Room> rooms = roomRepository.findByRoomTypeIdAndState(roomTypeId, State.AVAILABLE);
        
        return rooms.stream()
                .map(roomMapper::toRoomResponse)
                .collect(Collectors.toList());
    }
    
    @Override
    public RoomResponse createRoom(Long hotelId, CreateRoomRequest createRoomRequest) {
        //get RoomType by id
        RoomType roomType = roomTypeRepository.findById(createRoomRequest.getRoomTypeId())
                .filter(RoomType::getIsActive)
                .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));

        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));

        return roomMapper.toRoomResponse(
                roomRepository.save(
                        roomMapper.toRoom(createRoomRequest, hotel, roomType)
                )
        );
    }

    @Override
    @Transactional
    public RoomResponse updateRoom(Long hotelId,  Long id, UpdateRoomRequest updateRoomRequest) {
        Room room = roomRepository.findByIdAndHotelId(id, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        
        // Validate roomTypeId if provided in update
        if (updateRoomRequest.getRoomTypeId() != null) {
            roomTypeRepository.findById(updateRoomRequest.getRoomTypeId())
                    .filter(RoomType::getIsActive)
                    .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));
        }
        
        roomMapper.updateRoomFromRequest(updateRoomRequest, room);
        Room updatedRoom = roomRepository.save(room);
        return roomMapper.toRoomResponse(updatedRoom);
    }

    @Override
    @Transactional
    public boolean deleteRoom(Long hotelId, Long id) {
        return roomRepository.findByIdAndHotelId(id, hotelId).map(room -> {
            roomRepository.delete(room);
            return true;
        }).orElse(false);
    }
}