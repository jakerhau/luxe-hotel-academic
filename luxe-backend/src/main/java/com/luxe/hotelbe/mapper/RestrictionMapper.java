package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateRestrictionRequest;
import com.luxe.hotelbe.dto.request.UpdateRestrictionRequest;
import com.luxe.hotelbe.dto.response.RestrictionResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Restriction;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.*;

import java.util.List;

@Mapper(componentModel = "spring", imports = {java.time.LocalDate.class})
public interface RestrictionMapper {

    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "roomTypeId", source = "roomType.id")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "date", expression = "java(restriction.getDate())")
    RestrictionResponse toRestrictionResponse(Restriction restriction);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "roomType", source = "roomType")
    @Mapping(target = "date", expression = "java(LocalDate.parse(request.getDate()))")
    Restriction toRestriction(CreateRestrictionRequest request, RoomType roomType, Hotel hotel);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", ignore = true)
    @Mapping(target = "roomType", source = "roomType")
    @Mapping(target = "date", expression = "java(request.getDate() != null ? LocalDate.parse(request.getDate()) : restriction.getDate())")
    void updateRestrictionFromRequest(UpdateRestrictionRequest request, @MappingTarget Restriction restriction, RoomType roomType);
    
    List<RestrictionResponse> toRestrictionResponseList(List<Restriction> restrictions);
}
