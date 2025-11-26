package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateRoomRequest;
import com.luxe.hotelbe.dto.request.UpdateRoomRequest;
import com.luxe.hotelbe.dto.response.RoomResponse;

import java.time.LocalDate;
import java.util.List;

public interface RoomService {
    public List<RoomResponse> getAllRooms(Long hotelId);
    public RoomResponse getRoomById(Long hotelId, Long id);
    public List<RoomResponse> getRoomsByRoomTypeId(Long hotelId, Long roomTypeId);
    public List<RoomResponse> getAvailableRooms(Long hotelId);
    public List<RoomResponse> getAvailableRoomsForCheckIn(Long roomTypeId, LocalDate date);
    public RoomResponse createRoom(Long hotelId, CreateRoomRequest createRoomRequest);
    public RoomResponse updateRoom(Long hotelId, Long id, UpdateRoomRequest updateRoomRequest);
    public boolean deleteRoom(Long hotelId, Long id);
}
