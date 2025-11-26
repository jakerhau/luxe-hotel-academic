package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.CreateRestrictionRequest;
import com.luxe.hotelbe.dto.request.UpdateRestrictionRequest;
import com.luxe.hotelbe.dto.response.RestrictionResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Restriction;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.RestrictionMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RestrictionRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import com.luxe.hotelbe.service.RestrictionService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@RequiredArgsConstructor
public class RestrictionServiceImp implements RestrictionService {

    HotelRepository hotelRepository;
    RestrictionRepository restrictionRepository;
    RoomTypeRepository roomTypeRepository;
    RestrictionMapper restrictionMapper;

    @Override
    @Transactional(readOnly = true)
    public List<RestrictionResponse> getAllRestrictions(Long hotelId) {
        validateHotelExists(hotelId);
        List<Restriction> restrictions = restrictionRepository.findByHotelId(hotelId);
        return restrictionMapper.toRestrictionResponseList(restrictions);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RestrictionResponse> getRestrictionsByRoomType(Long hotelId, Long roomTypeId) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        List<Restriction> restrictions = restrictionRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId);
        return restrictionMapper.toRestrictionResponseList(restrictions);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<RestrictionResponse> getRestrictionsByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateDateRange(startDate, endDate);
        List<Restriction> restrictions = restrictionRepository.findByHotelIdAndRoomTypeIdAndDateBetween(hotelId, roomTypeId, startDate, endDate);
        return restrictionMapper.toRestrictionResponseList(restrictions);
    }
    
    @Override
    @Transactional(readOnly = true)
    public RestrictionResponse getRestrictionById(Long hotelId, Long restrictionId) {
        validateHotelExists(hotelId);
        Restriction restriction = restrictionRepository.findByIdAndHotelId(restrictionId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.RESTRICTION_NOT_FOUND));
        return restrictionMapper.toRestrictionResponse(restriction);
    }
    
    @Override
    @Transactional(readOnly = true)
    public RestrictionResponse getRestrictionByDetails(Long hotelId, Long roomTypeId, LocalDate date, String scope) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateScope(scope);
        Restriction restriction = restrictionRepository.findByHotelIdAndRoomTypeIdAndDateAndScope(hotelId, roomTypeId, date, scope)
                .orElseThrow(() -> new AppException(ErrorCode.RESTRICTION_NOT_FOUND));
        return restrictionMapper.toRestrictionResponse(restriction);
    }

    @Override
    @Transactional
    public RestrictionResponse addRestriction(Long hotelId, CreateRestrictionRequest request) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, request.getRoomTypeId());
        validateBusinessRules(request);
        
        // Check if restriction already exists
        LocalDate date = LocalDate.parse(request.getDate());
        if (restrictionRepository.existsByHotelIdAndRoomTypeIdAndDateAndScope(hotelId, request.getRoomTypeId(), date, request.getScope())) {
            throw new AppException(ErrorCode.RESTRICTION_ALREADY_EXISTS);
        }

        RoomType roomType = roomTypeRepository.findByIdAndHotelIdAndIsActiveTrue(request.getRoomTypeId(), hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));

        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));

        Restriction restriction = restrictionMapper.toRestriction(request, roomType, hotel);
        Restriction savedRestriction = restrictionRepository.save(restriction);
        return restrictionMapper.toRestrictionResponse(savedRestriction);
    }

    @Override
    @Transactional
    public RestrictionResponse updateRestriction(Long hotelId, Long restrictionId, UpdateRestrictionRequest request) {
        validateHotelExists(hotelId);
        Restriction restriction = restrictionRepository.findByIdAndHotelId(restrictionId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.RESTRICTION_NOT_FOUND));
        
        // Validate business rules if provided
        if (request.getMinLos() != null || request.getMaxLos() != null) {
            validateBusinessRules(request);
        }
        
        // Keep existing room type (UpdateRestrictionRequest doesn't have roomTypeId)
        RoomType roomType = restriction.getRoomType();
        
        restrictionMapper.updateRestrictionFromRequest(request, restriction, roomType);
        Restriction updatedRestriction = restrictionRepository.save(restriction);
        return restrictionMapper.toRestrictionResponse(updatedRestriction);
    }

    @Override
    @Transactional
    public void deleteRestriction(Long hotelId, Long restrictionId) {
        validateHotelExists(hotelId);
        Restriction restriction = restrictionRepository.findByIdAndHotelId(restrictionId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.RESTRICTION_NOT_FOUND));
        restrictionRepository.delete(restriction);
    }
    
    @Override
    @Transactional
    public void deleteRestrictionByDetails(Long hotelId, Long roomTypeId, LocalDate date, String scope) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateScope(scope);
        Restriction restriction = restrictionRepository.findByHotelIdAndRoomTypeIdAndDateAndScope(hotelId, roomTypeId, date, scope)
                .orElseThrow(() -> new AppException(ErrorCode.RESTRICTION_NOT_FOUND));
        restrictionRepository.delete(restriction);
    }
    
    @Override
    public boolean restrictionExists(Long hotelId, Long roomTypeId, LocalDate date, String scope) {
        return restrictionRepository.existsByHotelIdAndRoomTypeIdAndDateAndScope(hotelId, roomTypeId, date, scope);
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
    
    private void validateDateRange(LocalDate startDate, LocalDate endDate) {
        if (startDate == null || endDate == null) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
        if (endDate.isBefore(startDate)) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
    }
    
    private void validateScope(String scope) {
        if (scope == null || (!scope.equals("ALL") && !scope.equals("DIRECT") && !scope.equals("OTA"))) {
            throw new AppException(ErrorCode.INVALID_SCOPE);
        }
    }
    
    private void validateBusinessRules(CreateRestrictionRequest request) {
        if (request.getMinLos() != null && request.getMaxLos() != null) {
            if (request.getMinLos() > request.getMaxLos()) {
                throw new AppException(ErrorCode.INVALID_LOS_RANGE);
            }
        }
    }
    
    private void validateBusinessRules(UpdateRestrictionRequest request) {
        if (request.getMinLos() != null && request.getMaxLos() != null) {
            if (request.getMinLos() > request.getMaxLos()) {
                throw new AppException(ErrorCode.INVALID_LOS_RANGE);
            }
        }
    }
}
