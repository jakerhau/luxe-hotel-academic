package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateRoomType;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

@Mapper(componentModel = "spring")
public interface RoomTypeMapper {
    RoomTypeResponse toRoomTypeResponse(RoomType roomType);

    @Mappings({
            @Mapping(target = "id", ignore = true),
            @Mapping(target = "hotel", source = "hotel"),
            @Mapping(target = "name", source = "createRoomType.name"),
            @Mapping(target = "description", source = "createRoomType.description"),
            @Mapping(target = "amenities", source = "createRoomType.amenities"),
            @Mapping(target = "coverImage", source = "createRoomType.coverImage"),
            @Mapping(target = "galleryImages", source = "createRoomType.galleryImages"),
            @Mapping(target = "code", ignore = true),
            @Mapping(target = "capacity", ignore = true),
            @Mapping(target = "isActive", ignore = true)
    })
    RoomType toRoomType(CreateRoomType createRoomType, Hotel hotel) ;
}
