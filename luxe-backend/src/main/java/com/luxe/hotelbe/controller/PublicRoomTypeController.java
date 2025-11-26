package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.service.RoomTypeService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/room-types")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class PublicRoomTypeController {
    RoomTypeService roomTypeService;

    @GetMapping
    public ApiResponse<List<RoomTypeResponse>> getAllRoomTypesFromAllHotels() {
        return ApiResponse.<List<RoomTypeResponse>>builder()
                .status(200)
                .message("Fetched all room types from all hotels")
                .result(roomTypeService.getAllRoomTypesFromAllHotels())
                .build();
    }

    @GetMapping("/featured")
    public ApiResponse<List<RoomTypeResponse>> getFeaturedRoomTypes() {
        return ApiResponse.<List<RoomTypeResponse>>builder()
                .status(200)
                .message("Fetched featured room types")
                .result(roomTypeService.getFeaturedRoomTypes())
                .build();
    }
}
