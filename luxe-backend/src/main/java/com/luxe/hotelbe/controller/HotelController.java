package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.HotelRequestDTO;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.HotelDetailResponse;
import com.luxe.hotelbe.dto.response.HotelResponse;
import com.luxe.hotelbe.service.HotelService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import jakarta.validation.Valid;
import java.util.List;

@RestController
@RequestMapping("/api/hotels")
@RequiredArgsConstructor
public class HotelController {

    private final HotelService hotelService;

    @GetMapping
    public ApiResponse<List<HotelResponse>> getAllHotels() {
        List<HotelResponse> hotels = hotelService.getAllHotels();
        return ApiResponse.<List<HotelResponse>>builder()
                .message("Fetched all hotels successfully")
                .result(hotels)
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<HotelResponse> getHotelById(@PathVariable Long id) {
        return hotelService.getHotelById(id)
                .map(hotel -> ApiResponse.<HotelResponse>builder()
                        .message("Fetched hotel successfully")
                        .result(hotel)
                        .build())
                .orElse(ApiResponse.<HotelResponse>builder()
                        .status(404)
                        .result(null)
                        .message("Hotel not found")
                        .build());
    }

    @GetMapping("/city/{city}")
    public ApiResponse<List<HotelResponse>> getHotelsByCity(@PathVariable String city) {
        return ApiResponse.<List<HotelResponse>>builder()
                .message("Fetched hotels successfully")
                .result(hotelService.getHotelsByCity(city))
                .build();

    }

    @GetMapping("/{id}/detail")
    public ApiResponse<HotelDetailResponse> getHotelDetail(@PathVariable Long id) {
        return hotelService.getHotelDetail(id)
                .map(detail -> ApiResponse.<HotelDetailResponse>builder()
                        .status(200)
                        .message("Fetched hotel detail successfully")
                        .result(detail)
                        .build())
                .orElse(ApiResponse.<HotelDetailResponse>builder()
                        .status(404)
                        .result(null)
                        .message("Hotel not found")
                        .build());
    }

    @PostMapping
    public ApiResponse<HotelResponse> createHotel(@Valid @RequestBody HotelRequestDTO request) {
        return ApiResponse.<HotelResponse>builder()
                .message("Hotel created successfully")
                .result(hotelService.createHotel(request))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<HotelResponse> updateHotel(@PathVariable Long id, @Valid @RequestBody HotelRequestDTO request) {
        return hotelService.updateHotel(id, request)
                .map(updateHotel -> ApiResponse.<HotelResponse>builder()
                        .status(200)
                        .result(updateHotel)
                        .message("Hotel updated successfully")
                        .build())
                .orElseGet(() -> ApiResponse.<HotelResponse>builder()
                        .status(404)
                        .result(null)
                        .message("Hotel not found")
                        .build());
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteHotel(@PathVariable Long id) {
        boolean deleted = hotelService.deleteHotel(id);
        if (deleted) {
            return ApiResponse.<Void>builder()
                    .message("Hotel deleted successfully")
                    .build();
        } else {
            return ApiResponse.<Void>builder()
                    .status(404)
                    .message("Hotel not found")
                    .build();
        }
    }
}
