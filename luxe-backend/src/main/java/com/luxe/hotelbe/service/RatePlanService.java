package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.CreateRatePlan;
import com.luxe.hotelbe.dto.request.UpdateRatePlan;
import com.luxe.hotelbe.dto.response.RatePlanResponse;

import java.util.List;

public interface RatePlanService {
    List<RatePlanResponse> getAllRatePlans(Long hotelId);
    
    RatePlanResponse getRatePlanById(Long hotelId, Long ratePlanId);
    
    RatePlanResponse createRatePlan(Long hotelId, CreateRatePlan request);
    
    RatePlanResponse updateRatePlan(Long hotelId, Long ratePlanId, UpdateRatePlan request);
    
    void deleteRatePlan(Long hotelId, Long ratePlanId);
}
