package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.CreateRoomType;
import com.luxe.hotelbe.dto.request.UpdateRoomType;
import com.luxe.hotelbe.dto.response.RoomTypeDetailResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Inventory;
import com.luxe.hotelbe.entity.HotelService;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.RoomTypeMapper;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.RoomTypeService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Slf4j
public class RoomTypeServiceImp implements RoomTypeService {

    @Autowired
    HotelRepository hotelRepository;

    @Autowired
    RoomTypeMapper roomTypeMapper;

    @Autowired
    RoomTypeRepository roomTypeRepository;

    @Autowired
    RateRepository rateRepository;

    @Autowired
    RatePlanRepository ratePlanRepository;

    @Autowired
    HotelServiceRepository hotelServiceRepository;

    @Autowired
    InventoryRepository inventoryRepository;

    @Override
    public RoomTypeResponse createRoomType(Long hotelId, CreateRoomType request) {
        if(hotelId != null){
            Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                    .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

            RoomType roomType = roomTypeMapper.toRoomType(request, hotel);
            RoomType saved = roomTypeRepository.save(roomType);
            return roomTypeMapper.toRoomTypeResponse(saved);
        }
        throw new AppException(ErrorCode.HOTEL_NOT_FOUND);
    }

    @Override
    public List<RoomTypeResponse> getAllRoomTypes(Long hotelId) {
        if (hotelId == null) {
            throw new AppException(ErrorCode.HOTEL_NOT_FOUND);
        }
        // Ensure hotel exists
        hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        return roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId).stream()
                .map(roomTypeMapper::toRoomTypeResponse)
                .collect(Collectors.toList());
    }

    @Override
    public List<RoomTypeResponse> getAllRoomTypesFromAllHotels() {
        return roomTypeRepository.findByIsActiveTrue().stream()
                .map(this::toRoomTypeResponseWithPricing)
                .collect(Collectors.toList());
    }

    @Override
    public List<RoomTypeResponse> getFeaturedRoomTypes() {
        // Get 3 most recent room types (latest created by ID)
        return roomTypeRepository.findTop3ByIsActiveTrueOrderByIdDesc().stream()
                .map(this::toRoomTypeResponseWithPricing)
                .collect(Collectors.toList());
    }

    /**
     * Helper method to convert RoomType to RoomTypeResponse with pricing information
     */
    private RoomTypeResponse toRoomTypeResponseWithPricing(RoomType roomType) {
        RoomTypeResponse response = roomTypeMapper.toRoomTypeResponse(roomType);
        
        // Set hotelId
        response.setHotelId(roomType.getHotel().getId());
        
        // Get pricing range from rates
        List<Rate> rates = rateRepository.findByHotelIdAndRoomTypeId(
            roomType.getHotel().getId(), 
            roomType.getId()
        );
        
        if (!rates.isEmpty()) {
            RoomTypeResponse.PricingRange pricingRange = new RoomTypeResponse.PricingRange();
            pricingRange.setMinPrice(rates.stream()
                    .map(Rate::getPrice)
                    .min(BigDecimal::compareTo)
                    .orElse(BigDecimal.ZERO));
            pricingRange.setMaxPrice(rates.stream()
                    .map(Rate::getPrice)
                    .max(BigDecimal::compareTo)
                    .orElse(BigDecimal.ZERO));
            pricingRange.setCurrency(rates.get(0).getCurrency());
            response.setPricingRange(pricingRange);
        }
        
        return response;
    }

    @Override
    public RoomTypeResponse getRoomTypeById(Long hotelId, Long id) {
        if (hotelId == null || id == null) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        RoomType roomType = roomTypeRepository.findByIdAndHotelId(id, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        return roomTypeMapper.toRoomTypeResponse(roomType);
    }

    @Override
    public RoomTypeResponse updateRoomType(Long hotelId, Long id, UpdateRoomType updateRoomType) {
        if (hotelId == null || id == null) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        RoomType roomType = roomTypeRepository.findByIdAndHotelId(id, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        if (updateRoomType.getName() != null && !updateRoomType.getName().isBlank()) {
            roomType.setName(updateRoomType.getName());
        }
        if (updateRoomType.getCapacity() != null) {
            roomType.setCapacity(updateRoomType.getCapacity());
        }

        if(updateRoomType.getDescription() != null) {
            roomType.setDescription(updateRoomType.getDescription());
        }

        if (updateRoomType.getAmenities() != null) {
            roomType.setAmenities(updateRoomType.getAmenities());
        }

        if (updateRoomType.getCoverImage() != null && !updateRoomType.getCoverImage().isBlank()) {
            roomType.setCoverImage(updateRoomType.getCoverImage());
        }

        if (updateRoomType.getGalleryImages() != null) {
            roomType.setGalleryImages(updateRoomType.getGalleryImages());
        }

        RoomType saved = roomTypeRepository.save(roomType);
        return roomTypeMapper.toRoomTypeResponse(saved);
    }

    @Override
    public boolean deleteRoomType(Long hotelId, Long id) {
        if (hotelId == null || id == null) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        RoomType roomType = roomTypeRepository.findByIdAndHotelId(id, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        roomType.setIsActive(false);
        roomTypeRepository.save(roomType);
        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<RoomTypeDetailResponse> getRoomTypeDetail(Long hotelId, Long roomTypeId) {
        return roomTypeRepository.findByIdAndHotelId(roomTypeId, hotelId)
                .map(roomType -> {
                    RoomTypeDetailResponse response = new RoomTypeDetailResponse();
                    
                    // Basic information
                    response.setId(roomType.getId());
                    response.setCode(roomType.getCode());
                    response.setName(roomType.getName());
                    response.setCapacity(roomType.getCapacity());
                    response.setDescription(roomType.getDescription());
                    response.setAmenities(roomType.getAmenities());
                    response.setCoverImage(roomType.getCoverImage());
                    response.setGalleryImages(roomType.getGalleryImages());
                    
                    // Pricing range
                    List<Rate> rates = rateRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId);
                    if (!rates.isEmpty()) {
                        RoomTypeDetailResponse.PricingRange pricingRange = new RoomTypeDetailResponse.PricingRange();
                        pricingRange.setMinPrice(rates.stream()
                                .map(Rate::getPrice)
                                .min(BigDecimal::compareTo)
                                .orElse(BigDecimal.ZERO));
                        pricingRange.setMaxPrice(rates.stream()
                                .map(Rate::getPrice)
                                .max(BigDecimal::compareTo)
                                .orElse(BigDecimal.ZERO));
                        pricingRange.setCurrency(rates.get(0).getCurrency());
                        response.setPricingRange(pricingRange);
                    }
                    
                    // Rate plans
                    List<RatePlan> ratePlans = ratePlanRepository.findByHotelIdAndIsActiveTrue(hotelId);
                    List<RoomTypeDetailResponse.RatePlanInfo> ratePlanInfos = ratePlans.stream()
                            .map(ratePlan -> {
                                RoomTypeDetailResponse.RatePlanInfo rpi = new RoomTypeDetailResponse.RatePlanInfo();
                                rpi.setId(ratePlan.getId());
                                rpi.setCode(ratePlan.getCode());
                                rpi.setName(ratePlan.getName());
                                rpi.setPolicyJson(ratePlan.getPolicyJson());
                                return rpi;
                            })
                            .collect(Collectors.toList());
                    response.setRatePlans(ratePlanInfos);
                    
                    // Calculate total rooms and available rooms from inventory
                    List<Inventory> inventories = inventoryRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId);
                    int totalRooms = inventories.stream()
                            .mapToInt(Inventory::getAllotment)
                            .sum();
                    response.setTotalRooms(totalRooms);
                    
                    // For available rooms, we consider all inventory as available (no bookings/holds considered in detail view)
                    // This is a simplified view - for actual availability, need checkin/checkout dates
                    response.setAvailableRooms(totalRooms);
                    
                    // Hotel Services (formerly packages)
                    List<HotelService> hotelServices = hotelServiceRepository.findByHotelIdAndIsActiveTrue(hotelId);
                    List<RoomTypeDetailResponse.PackageInfo> packageInfos = hotelServices.stream()
                            .map(service -> {
                                RoomTypeDetailResponse.PackageInfo pi = new RoomTypeDetailResponse.PackageInfo();
                                pi.setId(service.getId());
                                pi.setCode(service.getName()); // HotelService doesn't have code, using name
                                pi.setName(service.getName());
                                pi.setDescription(service.getDescription());
                                pi.setPricingModel(service.getPricingModel());
                                return pi;
                            })
                            .collect(Collectors.toList());
                    response.setPackages(packageInfos);
                    
                    // Hotel information
                    RoomTypeDetailResponse.HotelInfo hotelInfo = new RoomTypeDetailResponse.HotelInfo();
                    hotelInfo.setId(roomType.getHotel().getId());
                    hotelInfo.setName(roomType.getHotel().getName());
                    hotelInfo.setCity(roomType.getHotel().getCity());
                    hotelInfo.setAddress(roomType.getHotel().getAddress());
                    hotelInfo.setContactPhone(roomType.getHotel().getContactPhone());
                    hotelInfo.setContactEmail(roomType.getHotel().getContactEmail());
                    hotelInfo.setCoverImage(roomType.getHotel().getCoverImage());
                    hotelInfo.setAmenities(roomType.getHotel().getAmenities());
                    
                    // Hotel services - add to hotel info
                    List<RoomTypeDetailResponse.ServiceInfo> serviceInfos = hotelServices.stream()
                            .map(service -> {
                                RoomTypeDetailResponse.ServiceInfo si = new RoomTypeDetailResponse.ServiceInfo();
                                si.setId(service.getId());
                                si.setName(service.getName());
                                si.setDescription(service.getDescription());
                                si.setCoverImage(service.getCoverImage());
                                si.setStatus(service.getStatus());
                                si.setPrice(service.getPrice());
                                si.setPricingModel(service.getPricingModel());
                                si.setMaxCapacity(service.getMaxCapacity());
                                si.setBookingDiscount(service.getBookingDiscount());
                                return si;
                            })
                            .collect(Collectors.toList());
                    hotelInfo.setServices(serviceInfos);
                    
                    response.setHotel(hotelInfo);
                    
                    return response;
                });
    }
}
