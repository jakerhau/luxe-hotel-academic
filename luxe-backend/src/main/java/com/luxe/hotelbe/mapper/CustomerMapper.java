package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.response.AvailableRoomTypeResponse;
import com.luxe.hotelbe.dto.response.RatePlanResponse;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.RatePlan;
import com.luxe.hotelbe.entity.RoomType;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Named;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;

@Mapper(componentModel = "spring", uses = {RoomTypeMapper.class, RatePlanMapper.class})
public interface CustomerMapper {

    @Mapping(target = "roomTypeId", source = "roomType.id")
    @Mapping(target = "roomTypeName", source = "roomType.name")
    @Mapping(target = "description", source = "roomType.description")
    @Mapping(target = "capacity", source = "roomType.capacity")
    @Mapping(target = "amenities", source = "roomType.amenities")
    @Mapping(target = "imageUrls", ignore = true) // TODO: Add image URLs
    @Mapping(target = "ratePlan", source = "ratePlan", qualifiedByName = "mapRatePlan")
    @Mapping(target = "availableRooms", source = "availableRooms")
    @Mapping(target = "totalRooms", source = "totalRooms")
    @Mapping(target = "isAvailable", source = "isAvailable")
    @Mapping(target = "checkinDate", source = "checkinDate")
    @Mapping(target = "checkoutDate", source = "checkoutDate")
    @Mapping(target = "nights", source = "nights")
    @Mapping(target = "totalPrice", source = "totalPrice")
    AvailableRoomTypeResponse toAvailableRoomTypeResponse(
            RoomType roomType,
            RatePlan ratePlan,
            BigDecimal price,
            String currency,
            Integer availableRooms,
            Integer totalRooms,
            Boolean isAvailable,
            String checkinDate,
            String checkoutDate,
            Integer nights,
            BigDecimal totalPrice
    );

    @Named("mapRatePlan")
    default RatePlanResponse mapRatePlan(RatePlan ratePlan) {
        if (ratePlan == null) {
            return null;
        }
        return RatePlanResponse.builder()
                .id(ratePlan.getId())
                .code(ratePlan.getCode())
                .name(ratePlan.getName())
                .policyJson(ratePlan.getPolicyJson())
                .build();
    }

    @Named("calculateNights")
    default Integer calculateNights(String checkinDate, String checkoutDate) {
        if (checkinDate == null || checkoutDate == null) {
            return 0;
        }
        LocalDate checkin = LocalDate.parse(checkinDate);
        LocalDate checkout = LocalDate.parse(checkoutDate);
        return (int) ChronoUnit.DAYS.between(checkin, checkout);
    }

    @Named("calculateTotalPrice")
    default BigDecimal calculateTotalPrice(BigDecimal price, Integer nights) {
        if (price == null || nights == null) {
            return BigDecimal.ZERO;
        }
        return price.multiply(BigDecimal.valueOf(nights));
    }

    @Named("calculateAveragePrice")
    default BigDecimal calculateAveragePrice(List<Rate> rates) {
        if (rates == null || rates.isEmpty()) {
            return BigDecimal.ZERO;
        }
        BigDecimal totalPrice = rates.stream()
                .map(Rate::getPrice)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return totalPrice.divide(BigDecimal.valueOf(rates.size()), 2, java.math.RoundingMode.HALF_UP);
    }

    @Named("calculateAvailableRooms")
    default Integer calculateAvailableRooms(List<com.luxe.hotelbe.entity.Inventory> inventories) {
        if (inventories == null || inventories.isEmpty()) {
            return 0;
        }
        return inventories.stream()
                .mapToInt(com.luxe.hotelbe.entity.Inventory::getAllotment)
                .sum();
    }
}
