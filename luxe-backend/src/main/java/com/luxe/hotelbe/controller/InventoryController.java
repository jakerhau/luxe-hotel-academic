package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateInventoryRequest;
import com.luxe.hotelbe.dto.request.UpdateInventoryRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.InventoryResponse;
import com.luxe.hotelbe.service.InventoryService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@RequestMapping("/api/hotels/{hotelId}/inventory")
@RequiredArgsConstructor
public class InventoryController {
    InventoryService inventoryService;

    /**
     * Get all inventory for a hotel
     */
    @GetMapping
    public ApiResponse<List<InventoryResponse>> getAllInventory(@PathVariable Long hotelId) {
        List<InventoryResponse> inventoryResponse = inventoryService.getAllInventoryByHotelId(hotelId);
        return ApiResponse.<List<InventoryResponse>>builder()
                .result(inventoryResponse)
                .message("Inventory fetched successfully")
                .build();
    }
    
    /**
     * Get inventory by room type
     */
    @GetMapping("/room-types/{roomTypeId}")
    public ApiResponse<List<InventoryResponse>> getInventoryByRoomType(
            @PathVariable Long hotelId, 
            @PathVariable Long roomTypeId) {
        List<InventoryResponse> inventoryResponse = inventoryService.getInventoryByRoomType(hotelId, roomTypeId);
        return ApiResponse.<List<InventoryResponse>>builder()
                .result(inventoryResponse)
                .message("Inventory by room type fetched successfully")
                .build();
    }
    
    /**
     * Get inventory by date range
     */
    @GetMapping("/room-types/{roomTypeId}/date-range")
    public ApiResponse<List<InventoryResponse>> getInventoryByDateRange(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate) {
        List<InventoryResponse> inventoryResponse = inventoryService.getInventoryByDateRange(hotelId, roomTypeId, startDate, endDate);
        return ApiResponse.<List<InventoryResponse>>builder()
                .result(inventoryResponse)
                .message("Inventory by date range fetched successfully")
                .build();
    }
    
    /**
     * Get specific inventory by ID
     */
    @GetMapping("/{inventoryId}")
    public ApiResponse<InventoryResponse> getInventoryById(@PathVariable Long hotelId, @PathVariable Long inventoryId) {
        InventoryResponse inventoryResponse = inventoryService.getInventoryById(hotelId, inventoryId);
        return ApiResponse.<InventoryResponse>builder()
                .result(inventoryResponse)
                .message("Inventory by ID fetched successfully")
                .build();
    }
    
    /**
     * Get inventory by room type and date
     */
    @GetMapping("/room-types/{roomTypeId}/date/{date}")
    public ApiResponse<InventoryResponse> getInventoryByDate(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        InventoryResponse inventoryResponse = inventoryService.getInventoryByDate(hotelId, roomTypeId, date);
        return ApiResponse.<InventoryResponse>builder()
                .result(inventoryResponse)
                .message("Inventory by date fetched successfully")
                .build();
    }
    
    /**
     * Create a new inventory
     */
    @PostMapping
    public ApiResponse<InventoryResponse> addInventory(@PathVariable Long hotelId, @Valid @RequestBody CreateInventoryRequest request) {
        InventoryResponse inventoryResponse = inventoryService.addInventory(hotelId, request);
        return ApiResponse.<InventoryResponse>builder()
                .result(inventoryResponse)
                .message("Inventory added successfully")
                .build();
    }

    /**
     * Update an existing inventory
     */
    @PutMapping("/{inventoryId}")
    public ApiResponse<InventoryResponse> updateInventory(
            @PathVariable Long hotelId, 
            @PathVariable Long inventoryId, 
            @Valid @RequestBody UpdateInventoryRequest request) {
        InventoryResponse inventoryResponse = inventoryService.updateInventory(hotelId, inventoryId, request);
        return ApiResponse.<InventoryResponse>builder()
                .result(inventoryResponse)
                .message("Inventory updated successfully")
                .build();
    }

    /**
     * Delete inventory by ID
     */
    @DeleteMapping("/{inventoryId}")
    public ApiResponse<Void> deleteInventory(@PathVariable Long hotelId, @PathVariable Long inventoryId) {
        inventoryService.deleteInventory(hotelId, inventoryId);
        return ApiResponse.<Void>builder()
                .message("Inventory deleted successfully")
                .build();
    }
    
    /**
     * Delete inventory by room type and date
     */
    @DeleteMapping("/room-types/{roomTypeId}/date/{date}")
    public ApiResponse<Void> deleteInventoryByDate(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        inventoryService.deleteInventoryByDate(hotelId, roomTypeId, date);
        return ApiResponse.<Void>builder()
                .message("Inventory deleted by date successfully")
                .build();
    }
    
    /**
     * Check if inventory exists
     */
    @GetMapping("/exists/room-types/{roomTypeId}/date/{date}")
    public ApiResponse<Boolean> inventoryExists(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @PathVariable @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        boolean exists = inventoryService.inventoryExists(hotelId, roomTypeId, date);
        return ApiResponse.<Boolean>builder()
                .message("Inventory existence checked")
                .result(exists)
                .build();
    }
}
