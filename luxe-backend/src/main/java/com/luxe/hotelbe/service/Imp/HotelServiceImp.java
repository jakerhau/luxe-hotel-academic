package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.request.HotelRequestDTO;
import com.luxe.hotelbe.dto.response.HotelDetailResponse;
import com.luxe.hotelbe.dto.response.HotelResponse;
import com.luxe.hotelbe.dto.response.HotelServiceResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.mapper.HotelMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.HotelServiceRepository;
import com.luxe.hotelbe.repository.RateRepository;
import com.luxe.hotelbe.repository.RatePlanRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import com.luxe.hotelbe.service.HotelService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@RequiredArgsConstructor
public class HotelServiceImp implements HotelService {

    HotelRepository hotelRepository;
    HotelMapper hotelMapper;
    RoomTypeRepository roomTypeRepository;
    RateRepository rateRepository;
    RatePlanRepository ratePlanRepository;
    HotelServiceRepository hotelServiceRepository;

    @Transactional(readOnly = true)
    public List<HotelResponse> getAllHotels() {
        List<HotelResponse> res =  hotelRepository.findByIsActiveTrue()
                .stream()
                .map(hotelMapper::toHotelResponse)
                .collect(Collectors.toList());
        for (HotelResponse hotelResponse : res) {
            List<Rate> rates = rateRepository.findByHotelId(hotelResponse.getId());
            if (!rates.isEmpty()) {
                if (!rates.isEmpty()) {
                    HotelDetailResponse.PricingRange pricingRange = new HotelDetailResponse.PricingRange();
                    pricingRange.setMinPrice(rates.stream()
                            .map(Rate::getPrice)
                            .min(BigDecimal::compareTo)
                            .orElse(BigDecimal.ZERO));
                    pricingRange.setMaxPrice(rates.stream()
                            .map(Rate::getPrice)
                            .max(BigDecimal::compareTo)
                            .orElse(BigDecimal.ZERO));
                    pricingRange.setCurrency(rates.get(0).getCurrency());
                    hotelResponse.setPricingRange(pricingRange);
                }
            }
            hotelResponse.setTotalRooms(roomTypeRepository.findByHotelId(hotelResponse.getId()).size());
        }
        return res;
    }

    @Transactional(readOnly = true)
    public Optional<HotelResponse> getHotelById(Long id) {
        return hotelRepository.findById(id)
                .filter(Hotel::getIsActive)
                .map(hotelMapper::toHotelResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<HotelDetailResponse> getHotelDetail(Long id) {
        return hotelRepository.findByIdAndIsActiveTrue(id)
                .map(hotel -> {
                    HotelDetailResponse response = new HotelDetailResponse();
                    
                    // Hotel information
                    response.setHotel(hotelMapper.toHotelResponse(hotel));
                    
                    // Room types with pricing
                    List<RoomType> roomTypes = roomTypeRepository.findByHotelIdAndIsActiveTrue(id);
                    List<HotelDetailResponse.RoomTypeWithPricing> roomTypesWithPricing = new ArrayList<>();
                    
                    for (RoomType roomType : roomTypes) {
                        HotelDetailResponse.RoomTypeWithPricing rtwp = new HotelDetailResponse.RoomTypeWithPricing();
                        rtwp.setId(roomType.getId());
                        rtwp.setCode(roomType.getCode());
                        rtwp.setName(roomType.getName());
                        rtwp.setCapacity(roomType.getCapacity());
                        rtwp.setDescription(roomType.getDescription());
                        rtwp.setAmenities(roomType.getAmenities());
                        rtwp.setCoverImage(roomType.getCoverImage());
                        rtwp.setGalleryImages(roomType.getGalleryImages());
                        
                        // Get pricing range from rates
                        List<Rate> rates = rateRepository.findByHotelIdAndRoomTypeId(id, roomType.getId());
                        if (!rates.isEmpty()) {
                            HotelDetailResponse.PricingRange pricingRange = new HotelDetailResponse.PricingRange();
                            pricingRange.setMinPrice(rates.stream()
                                    .map(Rate::getPrice)
                                    .min(BigDecimal::compareTo)
                                    .orElse(BigDecimal.ZERO));
                            pricingRange.setMaxPrice(rates.stream()
                                    .map(Rate::getPrice)
                                    .max(BigDecimal::compareTo)
                                    .orElse(BigDecimal.ZERO));
                            pricingRange.setCurrency(rates.get(0).getCurrency());
                            rtwp.setPricingRange(pricingRange);
                        }
                        
                        // Get rate plans for this room type
                        List<RatePlan> ratePlans = ratePlanRepository.findByHotelIdAndIsActiveTrue(id);
                        List<HotelDetailResponse.RatePlanInfo> ratePlanInfos = ratePlans.stream()
                                .map(ratePlan -> {
                                    HotelDetailResponse.RatePlanInfo rpi = new HotelDetailResponse.RatePlanInfo();
                                    rpi.setId(ratePlan.getId());
                                    rpi.setCode(ratePlan.getCode());
                                    rpi.setName(ratePlan.getName());
                                    rpi.setPolicyJson(ratePlan.getPolicyJson());
                                    return rpi;
                                })
                                .collect(Collectors.toList());
                        rtwp.setRatePlans(ratePlanInfos);
                        
                        roomTypesWithPricing.add(rtwp);
                    }
                    
                    response.setRoomTypes(roomTypesWithPricing);
                    
                    // Hotel Services
                    List<com.luxe.hotelbe.entity.HotelService> hotelServices = hotelServiceRepository.findByHotelIdAndIsActiveTrue(id);
                    List<HotelServiceResponse> hotelServiceResponses = hotelServices.stream()
                            .map(service -> HotelServiceResponse.builder()
                                    .id(service.getId())
                                    .hotelId(service.getHotel().getId())
                                    .name(service.getName())
                                    .description(service.getDescription())
                                    .coverImage(service.getCoverImage())
                                    .status(service.getStatus())
                                    .price(service.getPrice())
                                    .pricingModel(service.getPricingModel())
                                    .maxCapacity(service.getMaxCapacity())
                                    .bookingDiscount(service.getBookingDiscount() != null ? service.getBookingDiscount().doubleValue() : null)
                                    .isActive(service.getIsActive())
                                    .build())
                            .collect(Collectors.toList());
                    response.setHotelServices(hotelServiceResponses);
                    
                    return response;
                });
    }

    @Transactional(readOnly = true)
    public List<HotelResponse> getHotelsByCity(String city) {
        List<Hotel> listHotelsByCity = Optional.of(
                        hotelRepository.findByIsActiveTrue()
                                .stream()
                                .filter(hotel -> hotel.getCity().equalsIgnoreCase(city))
                                .toList()
                )
                .filter(list -> !list.isEmpty())
                .orElseThrow(() -> new RuntimeException("No hotels found in the specified city: " + city));

        return listHotelsByCity.stream()
                .map(hotelMapper::toHotelResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public HotelResponse createHotel(HotelRequestDTO request) {
        Hotel hotel = hotelMapper.toHotel(request);
        Hotel savedHotel = hotelRepository.save(hotel);
        return hotelMapper.toHotelResponse(savedHotel);
    }

    @Transactional
    public Optional<HotelResponse> updateHotel(Long id, HotelRequestDTO request) {
        return hotelRepository.findById(id)
                .map(existingHotel -> {
                    hotelMapper.updateHotelFromRequest(request, existingHotel);
            Hotel updatedHotel = hotelRepository.save(existingHotel);
            return hotelMapper.toHotelResponse(updatedHotel);
        });
    }

    @Transactional
    public boolean deleteHotel(Long id) {
        return hotelRepository.findById(id).map(hotel -> {
            hotel.setIsActive(false);
            hotelRepository.save(hotel);
            return true;
        }).orElse(false);
    }
}
