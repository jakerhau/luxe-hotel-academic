package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateRoomType;
import com.luxe.hotelbe.dto.request.UpdateRoomType;
import com.luxe.hotelbe.dto.response.RoomTypeDetailResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;

import java.util.List;
import java.util.Optional;

public interface RoomTypeService {
    public RoomTypeResponse createRoomType(Long hotelId, CreateRoomType request);
    public List<RoomTypeResponse> getAllRoomTypes(Long hotelId);
    public List<RoomTypeResponse> getAllRoomTypesFromAllHotels();
    public List<RoomTypeResponse> getFeaturedRoomTypes();
    public RoomTypeResponse getRoomTypeById(Long hotelId, Long id);
    public RoomTypeResponse updateRoomType(Long hotelId, Long id, UpdateRoomType updateRoomType);
    public boolean deleteRoomType(Long hotelId, Long id);
    public Optional<RoomTypeDetailResponse> getRoomTypeDetail(Long hotelId, Long roomTypeId);
}
