package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateRateRequest;
import com.luxe.hotelbe.dto.request.UpdateRateRequest;
import com.luxe.hotelbe.dto.response.RateResponse;

import java.time.LocalDate;
import java.util.List;

public interface RateService {
    
    /**
     * Get all rates for a hotel
     */
    List<RateResponse> getAllRates(Long hotelId);
    
    /**
     * Get rates by hotel and room type
     */
    List<RateResponse> getRatesByRoomType(Long hotelId, Long roomTypeId);
    
    /**
     * Get rates by hotel, room type and date range
     */
    List<RateResponse> getRatesByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate);
    
    /**
     * Get specific rate by ID
     */
    RateResponse getRateById(Long hotelId, Long rateId);
    
    /**
     * Get rate by hotel, room type, rate plan and date
     */
    RateResponse getRateByDetails(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date);
    
    /**
     * Create a new rate
     */
    RateResponse createRate(Long hotelId, CreateRateRequest request);
    
    /**
     * Update an existing rate
     */
    RateResponse updateRate(Long hotelId, Long rateId, UpdateRateRequest request);
    
    /**
     * Delete a rate
     */
    void deleteRate(Long hotelId, Long rateId);
    
    /**
     * Delete rate by details
     */
    void deleteRateByDetails(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date);
    
    /**
     * Check if rate exists
     */
    boolean rateExists(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date);
}
