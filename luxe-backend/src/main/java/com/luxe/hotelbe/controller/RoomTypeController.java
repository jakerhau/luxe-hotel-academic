package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateRoomType;
import com.luxe.hotelbe.dto.request.UpdateRoomType;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RoleResponse;
import com.luxe.hotelbe.dto.response.RoomTypeDetailResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.service.RoomTypeService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/hotels/{hotelId}/room-types")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class RoomTypeController {
    RoomTypeService roomTypeService;


    @GetMapping("/{roomTypeId}/detail")
    public ApiResponse<RoomTypeDetailResponse> getRoomTypeDetail(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId
    ) {
        return roomTypeService.getRoomTypeDetail(hotelId, roomTypeId)
                .map(detail -> ApiResponse.<RoomTypeDetailResponse>builder()
                        .status(200)
                        .message("Room type detail retrieved successfully")
                        .result(detail)
                        .build())
                .orElse(ApiResponse.<RoomTypeDetailResponse>builder()
                        .status(404)
                        .message("Room type not found")
                        .result(null)
                        .build());
    }

    @GetMapping
    public ApiResponse<List<RoomTypeResponse>> getAllRoomTypes(@PathVariable Long hotelId) {
        return ApiResponse.<List<RoomTypeResponse>>builder()
                .status(200)
                .message("Fetched all room types for hotel ID: " + hotelId)
                .result(roomTypeService.getAllRoomTypes(hotelId))
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<RoomTypeResponse> getRoomTypeById(@PathVariable Long hotelId, @PathVariable Long id) {
        return ApiResponse.<RoomTypeResponse>builder()
                .status(200)
                .message("Fetched room type by ID: " + id)
                .result(roomTypeService.getRoomTypeById(hotelId, id))
                .build();
    }

    @PostMapping
    public ApiResponse<RoomTypeResponse> createRoomType(@PathVariable Long hotelId, @RequestBody CreateRoomType createRoomType) {
        return ApiResponse.<RoomTypeResponse>builder()
                .status(201)
                .message("Created room type for hotel ID: " + hotelId)
                .result(roomTypeService.createRoomType(hotelId, createRoomType))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<RoomTypeResponse> updateRoomType(
            @PathVariable Long id,
            @PathVariable Long hotelId,
            @RequestBody UpdateRoomType updateRoomType
    ){
        return ApiResponse.<RoomTypeResponse>builder()
                .status(200)
                .message("Updated room type ID: " + id)
                .result(roomTypeService.updateRoomType(hotelId, id, updateRoomType))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteRoomType(@PathVariable Long hotelId, @PathVariable Long id) {
        boolean deleted = roomTypeService.deleteRoomType(hotelId, id);
        if(deleted) {
            return ApiResponse.<Void>builder()
                    .status(200)
                    .message("Deleted room type ID: " + id)
                    .build();
        } else {
            return ApiResponse.<Void>builder()
                    .status(404)
                    .message("Room type ID: " + id + " not found")
                    .build();
        }
    }

}
