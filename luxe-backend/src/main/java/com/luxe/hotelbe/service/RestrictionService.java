package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateRestrictionRequest;
import com.luxe.hotelbe.dto.request.UpdateRestrictionRequest;
import com.luxe.hotelbe.dto.response.RestrictionResponse;

import java.time.LocalDate;
import java.util.List;

public interface RestrictionService {

    /**
     * Get all restrictions for a hotel
     */
    List<RestrictionResponse> getAllRestrictions(Long hotelId);
    
    /**
     * Get restrictions by room type
     */
    List<RestrictionResponse> getRestrictionsByRoomType(Long hotelId, Long roomTypeId);
    
    /**
     * Get restrictions by date range
     */
    List<RestrictionResponse> getRestrictionsByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    /**
     * Get specific restriction by ID
     */
    RestrictionResponse getRestrictionById(Long hotelId, Long restrictionId);
    
    /**
     * Get restriction by room type, date and scope
     */
    RestrictionResponse getRestrictionByDetails(Long hotelId, Long roomTypeId, LocalDate date, String scope);
    
    /**
     * Create a new restriction
     */
    RestrictionResponse addRestriction(Long hotelId, CreateRestrictionRequest request);
    
    /**
     * Update an existing restriction
     */
    RestrictionResponse updateRestriction(Long hotelId, Long restrictionId, UpdateRestrictionRequest request);
    
    /**
     * Delete a restriction
     */
    void deleteRestriction(Long hotelId, Long restrictionId);
    
    /**
     * Delete restriction by details
     */
    void deleteRestrictionByDetails(Long hotelId, Long roomTypeId, LocalDate date, String scope);
    
    /**
     * Check if restriction exists
     */
    boolean restrictionExists(Long hotelId, Long roomTypeId, LocalDate date, String scope);
}
