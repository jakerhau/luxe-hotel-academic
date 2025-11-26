package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.CreateRateRequest;
import com.luxe.hotelbe.dto.request.UpdateRateRequest;
import com.luxe.hotelbe.dto.response.RateResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.RateMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RatePlanRepository;
import com.luxe.hotelbe.repository.RateRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import com.luxe.hotelbe.service.RateService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.annotation.Propagation;

import java.time.LocalDate;
import java.util.List;

@Service
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class RateServiceImp implements RateService {
    
    RateRepository rateRepository;
    HotelRepository hotelRepository;
    RoomTypeRepository roomTypeRepository;
    RatePlanRepository ratePlanRepository;
    RateMapper rateMapper;
    
    @Override
    @Transactional(readOnly = true)
    public List<RateResponse> getAllRates(Long hotelId) {
        validateHotelExists(hotelId);
        List<Rate> rates = rateRepository.findByHotelId(hotelId);
        return rateMapper.toRateResponseList(rates);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RateResponse> getRatesByRoomType(Long hotelId, Long roomTypeId) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        List<Rate> rates = rateRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId);
        return rateMapper.toRateResponseList(rates);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RateResponse> getRatesByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateDateRange(startDate, endDate);
        List<Rate> rates = rateRepository.findByHotelIdAndRoomTypeIdAndDateBetween(hotelId, roomTypeId, startDate, endDate);
        return rateMapper.toRateResponseList(rates);
    }
    
    @Override
    @Transactional(readOnly = true)
    public RateResponse getRateById(Long hotelId, Long rateId) {
        validateHotelExists(hotelId);
        Rate rate = rateRepository.findById(rateId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_NOT_FOUND));
        
        // Verify rate belongs to the hotel
        if (!rate.getHotel().getId().equals(hotelId)) {
            throw new AppException(ErrorCode.RATE_NOT_FOUND);
        }
        
        return rateMapper.toRateResponse(rate);
    }
    
    @Override
    @Transactional(readOnly = true)
    public RateResponse getRateByDetails(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateRatePlanExists(hotelId, ratePlanId);
        
        Rate rate = rateRepository.findByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(hotelId, roomTypeId, ratePlanId, date)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_NOT_FOUND));
        
        return rateMapper.toRateResponse(rate);
    }
    
    @Override
    @Transactional
    public RateResponse createRate(Long hotelId, CreateRateRequest request) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, request.getRoomTypeId());
        validateRatePlanExists(hotelId, request.getRatePlanId());
        
        // Check if rate already exists
        if (rateRepository.existsByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(
                hotelId, request.getRoomTypeId(), request.getRatePlanId(), request.getDate())) {
            throw new AppException(ErrorCode.RATE_ALREADY_EXISTS);
        }
        
        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));
        RoomType roomType = roomTypeRepository.findById(request.getRoomTypeId())
                .filter(RoomType::getIsActive)
                .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));
        RatePlan ratePlan = ratePlanRepository.findById(request.getRatePlanId())
                .filter(RatePlan::getIsActive)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_PLAN_NOT_FOUND));
        
        Rate rate = rateMapper.toRate(request, hotel, roomType, ratePlan);
        Rate savedRate = rateRepository.save(rate);
        
        return rateMapper.toRateResponse(savedRate);
    }
    
    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public RateResponse updateRate(Long hotelId, Long rateId, UpdateRateRequest request) {
        validateHotelExists(hotelId);
        
        Rate existingRate = rateRepository.findById(rateId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_NOT_FOUND));
        
        // Verify rate belongs to the hotel
        if (!existingRate.getHotel().getId().equals(hotelId)) {
            throw new AppException(ErrorCode.RATE_NOT_FOUND);
        }
        
        // Update fields using mapper
        rateMapper.updateRateFromRequest(request, existingRate);
        
        Rate updatedRate = rateRepository.save(existingRate);
        return rateMapper.toRateResponse(updatedRate);
    }
    
    @Override
    @Transactional
    public void deleteRate(Long hotelId, Long rateId) {
        validateHotelExists(hotelId);
        
        Rate rate = rateRepository.findById(rateId)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_NOT_FOUND));
        
        // Verify rate belongs to the hotel
        if (!rate.getHotel().getId().equals(hotelId)) {
            throw new AppException(ErrorCode.RATE_NOT_FOUND);
        }
        
        rateRepository.delete(rate);
    }
    
    @Override
    @Transactional
    public void deleteRateByDetails(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateRatePlanExists(hotelId, ratePlanId);
        
        Rate rate = rateRepository.findByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(hotelId, roomTypeId, ratePlanId, date)
                .orElseThrow(() -> new AppException(ErrorCode.RATE_NOT_FOUND));
        
        rateRepository.delete(rate);
    }
    
    @Override
    public boolean rateExists(Long hotelId, Long roomTypeId, Long ratePlanId, LocalDate date) {
        return rateRepository.existsByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(hotelId, roomTypeId, ratePlanId, date);
    }
    
    private void validateHotelExists(Long hotelId) {
        if (!hotelRepository.existsById(hotelId)) {
            throw new AppException(ErrorCode.HOTEL_NOT_FOUND);
        }
    }
    
    private void validateRoomTypeExists(Long hotelId, Long roomTypeId) {
        if (!roomTypeRepository.existsByIdAndHotelId(roomTypeId, hotelId)) {
            throw new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND);
        }
    }
    
    private void validateRatePlanExists(Long hotelId, Long ratePlanId) {
        if (!ratePlanRepository.existsByIdAndHotelId(ratePlanId, hotelId)) {
            throw new AppException(ErrorCode.RATE_PLAN_NOT_FOUND);
        }
    }
    
    private void validateDateRange(LocalDate startDate, LocalDate endDate) {
        if (startDate == null || endDate == null) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
        if (endDate.isBefore(startDate)) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
    }
}
