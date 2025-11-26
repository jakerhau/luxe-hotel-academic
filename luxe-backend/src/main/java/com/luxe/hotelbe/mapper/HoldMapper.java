package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.HoldRequest;
import com.luxe.hotelbe.dto.response.HoldResponse;
import com.luxe.hotelbe.entity.Hold;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.HotelService;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface HoldMapper {
    
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "token", ignore = true)
    @Mapping(target = "state", ignore = true) // Will be set to "ACTIVE" in service
    @Mapping(target = "expiresAt", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "checkinDate", expression = "java(java.time.LocalDate.parse(request.getCheckinDate()))")
    @Mapping(target = "checkoutDate", expression = "java(java.time.LocalDate.parse(request.getCheckoutDate()))")
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "hotelService", source = "hotelService")
    Hold toHold(HoldRequest request, Hotel hotel, RoomType roomType, RatePlan ratePlan, HotelService hotelService);
    
    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "hotelName", source = "hotel.name")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "ratePlanName", source = "ratePlan.name")
    @Mapping(target = "packageName", expression = "java(hold.getHotelService() != null ? hold.getHotelService().getName() : null)")
    @Mapping(target = "checkinDate", expression = "java(hold.getCheckinDate().toString())")
    @Mapping(target = "checkoutDate", expression = "java(hold.getCheckoutDate().toString())")
    @Mapping(target = "expiresAt", expression = "java(hold.getExpiresAt().toString())")
    @Mapping(target = "holdId", source = "hold.id")
    HoldResponse toHoldResponse(Hold hold);
}