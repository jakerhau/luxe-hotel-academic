package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateRoomRequest;
import com.luxe.hotelbe.dto.request.UpdateRoomRequest;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Room;

import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface RoomMapper {

    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "hotelName", source = "hotel.name")
    @Mapping(target = "roomTypeId", source = "roomType.id")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "roomTypeCode", source = "roomType.code")
    RoomResponse toRoomResponse(Room room);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "roomType", source = "roomType")
    Room toRoom(CreateRoomRequest createRoomRequest, Hotel hotel, RoomType roomType);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateRoomFromRequest(UpdateRoomRequest updateRoomRequest, @MappingTarget Room room);

}
