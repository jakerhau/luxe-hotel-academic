package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateInventoryRequest;
import com.luxe.hotelbe.dto.request.UpdateInventoryRequest;
import com.luxe.hotelbe.dto.response.InventoryResponse;

import java.time.LocalDate;
import java.util.List;

public interface InventoryService {

    /**
     * Get all inventory for a hotel
     */
    List<InventoryResponse> getAllInventoryByHotelId(Long hotelId);
    
    /**
     * Get inventory by room type
     */
    List<InventoryResponse> getInventoryByRoomType(Long hotelId, Long roomTypeId);
    
    /**
     * Get inventory by date range
     */
    List<InventoryResponse> getInventoryByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    /**
     * Get specific inventory by ID
     */
    InventoryResponse getInventoryById(Long hotelId, Long inventoryId);
    
    /**
     * Get inventory by room type and date
     */
    InventoryResponse getInventoryByDate(Long hotelId, Long roomTypeId, LocalDate date);
    
    /**
     * Create a new inventory
     */
    InventoryResponse addInventory(Long hotelId, CreateInventoryRequest request);
    
    /**
     * Update an existing inventory
     */
    InventoryResponse updateInventory(Long hotelId, Long inventoryId, UpdateInventoryRequest request);
    
    /**
     * Delete an inventory
     */
    void deleteInventory(Long hotelId, Long inventoryId);
    
    /**
     * Delete inventory by room type and date
     */
    void deleteInventoryByDate(Long hotelId, Long roomTypeId, LocalDate date);
    
    /**
     * Check if inventory exists
     */
    boolean inventoryExists(Long hotelId, Long roomTypeId, LocalDate date);
}
