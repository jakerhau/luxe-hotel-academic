package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.CreateRatePlan;
import com.luxe.hotelbe.dto.request.UpdateRatePlan;
import com.luxe.hotelbe.dto.response.RatePlanResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.RatePlanMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RatePlanRepository;
import com.luxe.hotelbe.service.RatePlanService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class RatePlanServiceImp implements RatePlanService {
    
    RatePlanRepository ratePlanRepository;
    HotelRepository hotelRepository;
    RatePlanMapper ratePlanMapper;
    
    @Override
    public List<RatePlanResponse> getAllRatePlans(Long hotelId) {
        validateHotelExists(hotelId);
        List<RatePlan> ratePlans = ratePlanRepository.findByHotelIdAndIsActiveTrue(hotelId);
        return ratePlanMapper.toRatePlanResponseList(ratePlans);
    }
    
    @Override
    public RatePlanResponse getRatePlanById(Long hotelId, Long ratePlanId) {
        validateHotelExists(hotelId);
        RatePlan ratePlan = ratePlanRepository.findByHotelIdAndId(hotelId, ratePlanId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_PLAN_NOT_FOUND));
        return ratePlanMapper.toRatePlanResponse(ratePlan);
    }
    
    @Override
    @Transactional
    public RatePlanResponse createRatePlan(Long hotelId, CreateRatePlan request) {
        validateHotelExists(hotelId);
        
        // Check if rate plan code already exists for this hotel
        if (ratePlanRepository.existsByHotelIdAndCode(hotelId, request.getCode())) {
            throw new AppException(ErrorCode.RATE_PLAN_CODE_EXISTS);
        }
        
        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));
        
        RatePlan ratePlan = ratePlanMapper.toRatePlan(request, hotel);
        
        RatePlan savedRatePlan = ratePlanRepository.save(ratePlan);
        return ratePlanMapper.toRatePlanResponse(savedRatePlan);
    }
    
    @Override
    @Transactional
    public RatePlanResponse updateRatePlan(Long hotelId, Long ratePlanId, UpdateRatePlan request) {
        validateHotelExists(hotelId);
        
        RatePlan existingRatePlan = ratePlanRepository.findByHotelIdAndId(hotelId, ratePlanId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_PLAN_NOT_FOUND));
        
        // Check if new code conflicts with existing rate plans (excluding current one)
        if (ratePlanRepository.existsByHotelIdAndCodeAndIdNot(hotelId, request.getCode(), ratePlanId)) {
            throw new AppException(ErrorCode.RATE_PLAN_CODE_EXISTS);
        }
        
        // Update fields using mapper
        ratePlanMapper.updateRatePlanFromRequest(request, existingRatePlan);
        
        RatePlan updatedRatePlan = ratePlanRepository.save(existingRatePlan);
        return ratePlanMapper.toRatePlanResponse(updatedRatePlan);
    }
    
    @Override
    @Transactional
    public void deleteRatePlan(Long hotelId, Long ratePlanId) {
        validateHotelExists(hotelId);
        
        RatePlan ratePlan = ratePlanRepository.findByHotelIdAndId(hotelId, ratePlanId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_PLAN_NOT_FOUND));
        
        ratePlan.setIsActive(false);
        ratePlanRepository.save(ratePlan);
    }
    
    private void validateHotelExists(Long hotelId) {
        if (!hotelRepository.existsById(hotelId)) {
            throw new AppException(ErrorCode.HOTEL_NOT_FOUND);
        }
    }
}
