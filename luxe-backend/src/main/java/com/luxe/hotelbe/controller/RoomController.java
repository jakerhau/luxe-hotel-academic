package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateRoomRequest;
import com.luxe.hotelbe.dto.request.UpdateRoomRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.service.RoomService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import jakarta.validation.Valid;
import java.util.List;
import lombok.experimental.FieldDefaults;

@RestController
@RequestMapping("/api/hotels/{hotelId}/rooms")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class RoomController {

    RoomService roomService;

    @GetMapping
    public ApiResponse<List<RoomResponse>> getAllRooms(
            @PathVariable Long hotelId,
            @RequestParam (required = false) Long roomTypeId
            ) {
        if(roomTypeId != null){
            return ApiResponse.<List<RoomResponse>>builder()
                    .status(200)
                    .message("Fetched rooms for room type ID: " + roomTypeId)
                    .result(roomService.getRoomsByRoomTypeId(hotelId, roomTypeId))
                    .build();
        }
        return ApiResponse.<List<RoomResponse>>builder()
                .status(200)
                .message("Fetched all rooms for hotel ID: " + hotelId)
                .result(roomService.getAllRooms(hotelId))
                .build();
    }

    /*GetMapping
    public ApiResponse<List<RoomResponse>> getRoomsByRoomTypeId(
            @RequestParam Long roomTypeId
    ){
        return ApiResponse.<List<RoomResponse>>builder()
                .status(200)
                .message("Fetched rooms for room type ID: " + roomTypeId)
                .result(roomService.getRoomsByRoomTypeId(roomTypeId))
                .build();
    }*/

    @GetMapping("/{id}")
    public ApiResponse<RoomResponse> getRoomById(@PathVariable Long hotelId, @PathVariable Long id) {
        return ApiResponse.<RoomResponse>builder()
                .status(200)
                .message("Fetched room by ID: " + id)
                .result(roomService.getRoomById(hotelId, id))
                .build();
    }

    @GetMapping("/available")
    public ApiResponse<List<RoomResponse>> getAvailableRooms(@PathVariable Long hotelId) {
        return ApiResponse.<List<RoomResponse>>builder()
                .status(200)
                .message("Fetched available rooms")
                .result(roomService.getAvailableRooms(hotelId))
                .build();
    }


    @PostMapping
    public ApiResponse<RoomResponse> createRoom(@PathVariable Long hotelId, @Valid @RequestBody CreateRoomRequest createRoomRequest) {
        return ApiResponse.<RoomResponse>builder()
                .status(201)
                .message("Created room")
                .result(roomService.createRoom(hotelId, createRoomRequest))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<RoomResponse> updateRoom(@PathVariable Long hotelId, @PathVariable Long id, @Valid @RequestBody UpdateRoomRequest updateRoomRequest) {
        return ApiResponse.<RoomResponse>builder()
                .status(200)
                .message("Updated room")
                .result(roomService.updateRoom(hotelId, id, updateRoomRequest))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteRoom(@PathVariable Long hotelId, @PathVariable Long id) {
        if (roomService.deleteRoom(hotelId, id)) {
            return ApiResponse.<Void>builder()
                    .status(200)
                    .message("Deleted room")
                    .build();
        }
        return ApiResponse.<Void>builder()
                .status(404)
                .message("Room not found")
                .build();
    }
}
