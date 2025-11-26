package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateRateRequest;
import com.luxe.hotelbe.dto.request.UpdateRateRequest;
import com.luxe.hotelbe.dto.response.RateResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.*;

import java.util.List;

@Mapper(componentModel = "spring")
public interface RateMapper {
    
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "roomType", source = "roomType")
    @Mapping(target = "ratePlan", source = "ratePlan")
    @Mapping(target = "currency", source = "request.currency")
    Rate toRate(CreateRateRequest request, Hotel hotel, RoomType roomType, RatePlan ratePlan);
    
    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "roomTypeId", source = "roomType.id")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "ratePlanId", source = "ratePlan.id")
    @Mapping(target = "ratePlanName", source = "ratePlan.name")
    RateResponse toRateResponse(Rate rate);
    
    List<RateResponse> toRateResponseList(List<Rate> rates);
    
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateRateFromRequest(UpdateRateRequest request, @MappingTarget Rate rate);
}
