package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateRatePlan;
import com.luxe.hotelbe.dto.request.UpdateRatePlan;
import com.luxe.hotelbe.dto.response.RatePlanResponse;
import com.luxe.hotelbe.service.RatePlanService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import com.luxe.hotelbe.dto.response.ApiResponse;

import java.util.List;

@RestController
@RequestMapping("/api/hotels/{hotelId}/rate-plans")
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class RatePlanController {
    RatePlanService ratePlanService;


    @GetMapping
    public ApiResponse<List<RatePlanResponse>> getAllRatePlans(@PathVariable Long hotelId) {
        List<RatePlanResponse> ratePlans = ratePlanService.getAllRatePlans(hotelId);
        return ApiResponse.<List<RatePlanResponse>>builder()
                .message("Fetched all rate plans")
                .result(ratePlans)
                .build();
    }

    @GetMapping("/{ratePlanId}")
    public ApiResponse<RatePlanResponse> getRatePlanById(@PathVariable Long hotelId, @PathVariable Long ratePlanId) {
        RatePlanResponse ratePlan = ratePlanService.getRatePlanById(hotelId, ratePlanId);
        return ApiResponse.<RatePlanResponse>builder()
                .message("Fetched rate plan by ID")
                .result(ratePlan)
                .build();
    }

    @PostMapping
    public ApiResponse<RatePlanResponse> createRatePlan(@PathVariable Long hotelId, @Valid @RequestBody CreateRatePlan request) {
        RatePlanResponse createdRatePlan = ratePlanService.createRatePlan(hotelId, request);
        return ApiResponse.<RatePlanResponse>builder()
                .message("Created rate plan")
                .result(createdRatePlan)
                .build();
    }

    @PutMapping("/{ratePlanId}")
    public ApiResponse<RatePlanResponse> updateRatePlan(@PathVariable Long hotelId, @PathVariable Long ratePlanId, @Valid @RequestBody UpdateRatePlan request) {
        RatePlanResponse updatedRatePlan = ratePlanService.updateRatePlan(hotelId, ratePlanId, request);
        return ApiResponse.<RatePlanResponse>builder()
                .message("Updated rate plan")
                .result(updatedRatePlan)
                .build();
    }

    @DeleteMapping("/{ratePlanId}")
    public ApiResponse<Void> deleteRatePlan(@PathVariable Long hotelId, @PathVariable Long ratePlanId) {
        ratePlanService.deleteRatePlan(hotelId, ratePlanId);
        return ApiResponse.<Void>builder()
                .message("Deleted rate plan")
                .build();
    }
}
