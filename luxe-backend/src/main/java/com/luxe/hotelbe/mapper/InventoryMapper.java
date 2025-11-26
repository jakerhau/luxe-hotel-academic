package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateInventoryRequest;
import com.luxe.hotelbe.dto.request.UpdateInventoryRequest;
import com.luxe.hotelbe.dto.response.InventoryResponse;
import com.luxe.hotelbe.entity.Inventory;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.*;

import java.util.List;

@Mapper(componentModel = "spring", imports = {java.time.LocalDate.class})
public interface InventoryMapper {

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", ignore = true)
    @Mapping(target = "roomType", ignore = true)
    @Mapping(target = "date", expression = "java(LocalDate.parse(request.getDate()))")
    void updateInventoryFromRequest(UpdateInventoryRequest request, @MappingTarget Inventory inventory);

    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "roomTypeId", source = "roomType.id")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "available", source = "allotment")
    @Mapping(target = "booked", constant = "0")
    InventoryResponse toInventoryResponse(Inventory inventory);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "hotel", source = "hotel")
    @Mapping(target = "roomType", source = "roomType")
    @Mapping(target = "date", expression = "java(LocalDate.parse(request.getDate()))")
    Inventory toInventory(CreateInventoryRequest request, Hotel hotel, RoomType roomType);

    List<InventoryResponse> toInventoryResponseList(List<Inventory> inventories);


}
