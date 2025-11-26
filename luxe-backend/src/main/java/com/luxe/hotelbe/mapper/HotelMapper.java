package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.HotelRequestDTO;
import com.luxe.hotelbe.dto.response.HotelResponse;
import com.luxe.hotelbe.entity.Hotel;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface HotelMapper {

    @Mapping(target = "id", ignore = true)
    public Hotel toHotel(HotelRequestDTO request);

    public HotelResponse toHotelResponse(Hotel hotel);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    public void updateHotelFromRequest(HotelRequestDTO request, @MappingTarget Hotel hotel);
}