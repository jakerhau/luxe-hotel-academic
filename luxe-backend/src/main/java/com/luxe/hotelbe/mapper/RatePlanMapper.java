package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateRatePlan;
import com.luxe.hotelbe.dto.request.UpdateRatePlan;
import com.luxe.hotelbe.dto.response.RatePlanResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.RatePlan;
import org.mapstruct.*;

import java.util.List;

@Mapper(componentModel = "spring")
public interface RatePlanMapper {
    
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "name", source = "createRatePlan.name")
    RatePlan toRatePlan(CreateRatePlan createRatePlan, Hotel hotel);
    
    RatePlanResponse toRatePlanResponse(RatePlan ratePlan);
    
    List<RatePlanResponse> toRatePlanResponseList(List<RatePlan> ratePlans);
    
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", ignore = true)
    void updateRatePlanFromRequest(UpdateRatePlan updateRatePlan, @MappingTarget RatePlan ratePlan);
}
