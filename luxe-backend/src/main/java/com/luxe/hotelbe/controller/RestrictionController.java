package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateRestrictionRequest;
import com.luxe.hotelbe.dto.request.UpdateRestrictionRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RestrictionResponse;
import com.luxe.hotelbe.service.RestrictionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/hotels/{hotelId}/restrictions")
@FieldDefaults(makeFinal=true, level = lombok.AccessLevel.PRIVATE)
@RequiredArgsConstructor
public class RestrictionController {

    RestrictionService restrictionService;

    /**
     * Get all restrictions for a hotel
     */
    @GetMapping
    public ApiResponse<List<RestrictionResponse>> getAllRestrictions(@PathVariable Long hotelId) {
        List<RestrictionResponse> restrictions = restrictionService.getAllRestrictions(hotelId);
        return ApiResponse.<List<RestrictionResponse>>builder()
                .result(restrictions)
                .message("Restrictions retrieved successfully")
                .build();
    }
    
    /**
     * Get restrictions by room type
     */
    @GetMapping("/room-types/{roomTypeId}")
    public ApiResponse<List<RestrictionResponse>> getRestrictionsByRoomType(
            @PathVariable Long hotelId, 
            @PathVariable Long roomTypeId) {
        List<RestrictionResponse> restrictions = restrictionService.getRestrictionsByRoomType(hotelId, roomTypeId);
        return ApiResponse.<List<RestrictionResponse>>builder()
                .result(restrictions)
                .message("Restrictions by room type retrieved successfully")
                .build();
    }
    
    /**
     * Get restrictions by date range
     */
    @GetMapping("/room-types/{roomTypeId}/date-range")
    public ApiResponse<List<RestrictionResponse>> getRestrictionsByDateRange(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<RestrictionResponse> restrictions = restrictionService.getRestrictionsByDateRange(hotelId, roomTypeId, startDate, endDate);
        return ApiResponse.<List<RestrictionResponse>>builder()
                .result(restrictions)
                .message("Restrictions by date range retrieved successfully")
                .build();
    }
    
    /**
     * Get specific restriction by ID
     */
    @GetMapping("/{restrictionId}")
    public ApiResponse<RestrictionResponse> getRestrictionById(@PathVariable Long hotelId, @PathVariable Long restrictionId) {
        RestrictionResponse restriction = restrictionService.getRestrictionById(hotelId, restrictionId);
        return ApiResponse.<RestrictionResponse>builder()
                .result(restriction)
                .message("Restriction by ID retrieved successfully")
                .build();
    }
    
    /**
     * Get restriction by room type, date and scope
     */
    @GetMapping("/room-types/{roomTypeId}/date/{date}/scope/{scope}")
    public ApiResponse<RestrictionResponse> getRestrictionByDetails(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @PathVariable String scope) {
        RestrictionResponse restriction = restrictionService.getRestrictionByDetails(hotelId, roomTypeId, date, scope);
        return ApiResponse.<RestrictionResponse>builder()
                .result(restriction)
                .message("Restriction by details retrieved successfully")
                .build();
    }

    /**
     * Create a new restriction
     */
    @PostMapping
    public ApiResponse<RestrictionResponse> addRestriction(@PathVariable Long hotelId, @Valid @RequestBody CreateRestrictionRequest request) {
        RestrictionResponse restriction = restrictionService.addRestriction(hotelId, request);
        return ApiResponse.<RestrictionResponse>builder()
                .result(restriction)
                .message("Restriction added successfully")
                .build();
    }

    /**
     * Update an existing restriction
     */
    @PutMapping("/{restrictionId}")
    public ApiResponse<RestrictionResponse> updateRestriction(
            @PathVariable Long hotelId, 
            @PathVariable Long restrictionId, 
            @Valid @RequestBody UpdateRestrictionRequest request) {
        RestrictionResponse restriction = restrictionService.updateRestriction(hotelId, restrictionId, request);
        return ApiResponse.<RestrictionResponse>builder()
                .result(restriction)
                .message("Restriction updated successfully")
                .build();
    }

    /**
     * Delete restriction by ID
     */
    @DeleteMapping("/{restrictionId}")
    public ApiResponse<Void> deleteRestriction(@PathVariable Long hotelId, @PathVariable Long restrictionId) {
        restrictionService.deleteRestriction(hotelId, restrictionId);
        return ApiResponse.<Void>builder()
                .message("Restriction deleted successfully")
                .build();
    }
    
    /**
     * Delete restriction by details
     */
    @DeleteMapping("/room-types/{roomTypeId}/date/{date}/scope/{scope}")
    public ApiResponse<Void> deleteRestrictionByDetails(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @PathVariable String scope) {
        restrictionService.deleteRestrictionByDetails(hotelId, roomTypeId, date, scope);
        return ApiResponse.<Void>builder()
                .message("Restriction deleted by details successfully")
                .build();
    }
    
    /**
     * Check if restriction exists
     */
    @GetMapping("/exists/room-types/{roomTypeId}/date/{date}/scope/{scope}")
    public ApiResponse<Boolean> restrictionExists(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @PathVariable String scope) {
        boolean exists = restrictionService.restrictionExists(hotelId, roomTypeId, date, scope);
        return ApiResponse.<Boolean>builder()
                .message("Restriction existence checked")
                .result(exists)
                .build();
    }
}
