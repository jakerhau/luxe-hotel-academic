package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.entity.Hold;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.InventoryLedger;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.Mappings;

import java.time.LocalDate;

@Mapper(componentModel = "spring")
public interface InventoryLedgerMapper {

    @Mappings({
            @Mapping(target = "id", ignore = true),
            @Mapping(target = "hotel", source = "hotel"), // Ánh xạ hotel
            @Mapping(target = "roomType", source = "roomType"), // Ánh xạ roomType
            @Mapping(target = "hold", source = "hold"), // Ánh xạ hold
            @Mapping(target = "date", source = "date"), // Ánh xạ date
            @Mapping(target = "holdDelta", source = "holdDelta"),
            @Mapping(target = "bookDelta", constant = "0") // Gán bookDelta = 0
    })
    InventoryLedger createInventoryLedgerEntry(int holdDelta, LocalDate date, Hotel hotel, RoomType roomType, Hold hold);

}
