package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.CreateHotelServiceDto;
import com.luxe.hotelbe.dto.HotelServiceDto;
import com.luxe.hotelbe.dto.UpdateHotelServiceDto;
import com.luxe.hotelbe.service.HotelServiceService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controller for managing Hotel Services
 */
@RestController
@RequestMapping("/api/hotel-services")
@RequiredArgsConstructor
public class HotelServiceController {
    
    private final HotelServiceService hotelServiceService;
    
    /**
     * Get all services for a specific hotel
     * GET /api/hotel-services?hotelId={id}
     */
    @GetMapping
    public ResponseEntity<ApiResponse<List<HotelServiceDto>>> getAllServices(
            @RequestParam Long hotelId) {
        List<HotelServiceDto> services = hotelServiceService.getAllServicesByHotelId(hotelId);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Fetched hotel services successfully",
                services
        ));
    }
    
    /**
     * Get service by ID
     * GET /api/hotel-services/{id}
     */
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<HotelServiceDto>> getServiceById(@PathVariable Long id) {
        HotelServiceDto service = hotelServiceService.getServiceById(id);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Fetched hotel service successfully",
                service
        ));
    }
    
    /**
     * Get service by ID and hotel ID
     * GET /api/hotel-services/{id}/hotel/{hotelId}
     */
    @GetMapping("/{id}/hotel/{hotelId}")
    public ResponseEntity<ApiResponse<HotelServiceDto>> getServiceByIdAndHotelId(
            @PathVariable Long id,
            @PathVariable Long hotelId) {
        HotelServiceDto service = hotelServiceService.getServiceByIdAndHotelId(id, hotelId);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Fetched hotel service successfully",
                service
        ));
    }
    
    /**
     * Get services by status
     * GET /api/hotel-services/status/{status}?hotelId={id}
     */
    @GetMapping("/status/{status}")
    public ResponseEntity<ApiResponse<List<HotelServiceDto>>> getServicesByStatus(
            @PathVariable String status,
            @RequestParam Long hotelId) {
        List<HotelServiceDto> services = hotelServiceService.getServicesByStatus(hotelId, status);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Fetched hotel services by status successfully",
                services
        ));
    }
    
    /**
     * Create new service
     * POST /api/hotel-services
     */
    @PostMapping
    public ResponseEntity<ApiResponse<HotelServiceDto>> createService(
            @Valid @RequestBody CreateHotelServiceDto dto) {
        HotelServiceDto service = hotelServiceService.createService(dto);
        return ResponseEntity.status(HttpStatus.CREATED).body(new ApiResponse<>(
                HttpStatus.CREATED.value(),
                "Hotel service created successfully",
                service
        ));
    }
    
    /**
     * Update existing service
     * PUT /api/hotel-services/{id}
     */
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<HotelServiceDto>> updateService(
            @PathVariable Long id,
            @Valid @RequestBody UpdateHotelServiceDto dto) {
        HotelServiceDto service = hotelServiceService.updateService(id, dto);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Hotel service updated successfully",
                service
        ));
    }
    
    /**
     * Delete service (soft delete)
     * DELETE /api/hotel-services/{id}
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteService(@PathVariable Long id) {
        hotelServiceService.deleteService(id);
        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Hotel service deleted successfully",
                null
        ));
    }
}
