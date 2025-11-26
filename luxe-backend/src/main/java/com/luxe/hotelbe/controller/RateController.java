package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateRateRequest;
import com.luxe.hotelbe.dto.request.UpdateRateRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RateResponse;
import com.luxe.hotelbe.service.RateService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/hotels/{hotelId}/rates")
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class RateController {
    
    RateService rateService;
    
    /**
     * Get all rates for a hotel
     */
    @GetMapping
    public ApiResponse<List<RateResponse>> getAllRates(@PathVariable Long hotelId) {
        List<RateResponse> rates = rateService.getAllRates(hotelId);
        return ApiResponse.<List<RateResponse>>builder()
                .message("Fetched all rates")
                .result(rates)
                .build();
    }
    
    /**
     * Get rates by room type
     */
    @GetMapping("/room-types/{roomTypeId}")
    public ApiResponse<List<RateResponse>> getRatesByRoomType(
            @PathVariable Long hotelId, 
            @PathVariable Long roomTypeId) {
        List<RateResponse> rates = rateService.getRatesByRoomType(hotelId, roomTypeId);
        return ApiResponse.<List<RateResponse>>builder()
                .message("Fetched rates by room type")
                .result(rates)
                .build();
    }
    
    /**
     * Get rates by date range
     */
    @GetMapping("/room-types/{roomTypeId}/date-range")
    public ApiResponse<List<RateResponse>> getRatesByDateRange(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<RateResponse> rates = rateService.getRatesByDateRange(hotelId, roomTypeId, startDate, endDate);
        return ApiResponse.<List<RateResponse>>builder()
                .message("Fetched rates by date range")
                .result(rates)
                .build();
    }
    
    /**
     * Get specific rate by ID
     */
    @GetMapping("/{rateId}")
    public ApiResponse<RateResponse> getRateById(@PathVariable Long hotelId, @PathVariable Long rateId) {
        RateResponse rate = rateService.getRateById(hotelId, rateId);
        return ApiResponse.<RateResponse>builder()
                .message("Fetched rate by ID")
                .result(rate)
                .build();
    }
    
    /**
     * Get rate by details (room type, rate plan, date)
     */
    @GetMapping("/room-types/{roomTypeId}/rate-plans/{ratePlanId}/date/{date}")
    public ApiResponse<RateResponse> getRateByDetails(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable Long ratePlanId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        RateResponse rate = rateService.getRateByDetails(hotelId, roomTypeId, ratePlanId, date);
        return ApiResponse.<RateResponse>builder()
                .message("Fetched rate by details")
                .result(rate)
                .build();
    }
    
    /**
     * Create a new rate
     */
    @PostMapping
    public ApiResponse<RateResponse> createRate(@PathVariable Long hotelId, @Valid @RequestBody CreateRateRequest request) {
        RateResponse createdRate = rateService.createRate(hotelId, request);
        return ApiResponse.<RateResponse>builder()
                .message("Created rate successfully")
                .result(createdRate)
                .build();
    }
    
    /**
     * Update an existing rate
     */
    @PutMapping("/{rateId}")
    public ApiResponse<RateResponse> updateRate(
            @PathVariable Long hotelId, 
            @PathVariable Long rateId, 
            @Valid @RequestBody UpdateRateRequest request) {
        RateResponse updatedRate = rateService.updateRate(hotelId, rateId, request);
        return ApiResponse.<RateResponse>builder()
                .message("Updated rate successfully")
                .result(updatedRate)
                .build();
    }
    
    /**
     * Delete a rate by ID
     */
    @DeleteMapping("/{rateId}")
    public ApiResponse<Void> deleteRate(@PathVariable Long hotelId, @PathVariable Long rateId) {
        rateService.deleteRate(hotelId, rateId);
        return ApiResponse.<Void>builder()
                .message("Deleted rate successfully")
                .build();
    }
    
    /**
     * Delete rate by details
     */
    @DeleteMapping("/room-types/{roomTypeId}/rate-plans/{ratePlanId}/date/{date}")
    public ApiResponse<Void> deleteRateByDetails(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable Long ratePlanId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        rateService.deleteRateByDetails(hotelId, roomTypeId, ratePlanId, date);
        return ApiResponse.<Void>builder()
                .message("Deleted rate by details successfully")
                .build();
    }
    
    /**
     * Check if rate exists
     */
    @GetMapping("/exists/room-types/{roomTypeId}/rate-plans/{ratePlanId}/date/{date}")
    public ApiResponse<Boolean> rateExists(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable Long ratePlanId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        boolean exists = rateService.rateExists(hotelId, roomTypeId, ratePlanId, date);
        return ApiResponse.<Boolean>builder()
                .message("Rate existence checked")
                .result(exists)
                .build();
    }
}
