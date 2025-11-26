package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.response.AvailableRoomTypeResponse;
import com.luxe.hotelbe.dto.response.RoomAvailabilityViewResponse;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Named;

import java.math.BigDecimal;
import java.util.List;

@Mapper(componentModel = "spring")
public interface AvailabilityMapper {

    /**
     * Map from RoomAvailabilityViewResponse to AvailableRoomTypeResponse
     * This handles the simple field mapping
     */
    @Mapping(target = "roomTypeId", source = "roomTypeId")
    @Mapping(target = "roomTypeName", source = "roomTypeName")
    @Mapping(target = "description", source = "description")
    @Mapping(target = "capacity", source = "capacity")
    @Mapping(target = "amenities", source = "amenities")
    @Mapping(target = "price", source = "price")
    @Mapping(target = "availableRooms", source = "availableRooms")
    @Mapping(target = "totalRooms", source = "totalInventory")
    @Mapping(target = "isAvailable", expression = "java(viewResponse.getAvailableRooms() > 0)")
    @Mapping(target = "currency", constant = "VND")
    @Mapping(target = "ratePlan", ignore = true) // Will be handled separately
    @Mapping(target = "imageUrls", source = "galleryImages") // Add image URLs
    @Mapping(target = "checkinDate", ignore = true) // Will be set from parameters
    @Mapping(target = "checkoutDate", ignore = true) // Will be set from parameters
    @Mapping(target = "nights", ignore = true) // Will be calculated from parameters
    @Mapping(target = "totalPrice", ignore = true) // Will be calculated
    AvailableRoomTypeResponse toAvailableRoomTypeResponse(RoomAvailabilityViewResponse viewResponse);

    /**
     * Calculate minimum available rooms from a list of view responses
     */
    @Named("calculateMinAvailableRooms")
    default Integer calculateMinAvailableRooms(List<RoomAvailabilityViewResponse> roomTypeData) {
        if (roomTypeData == null || roomTypeData.isEmpty()) {
            return 0;
        }
        return roomTypeData.stream()
                .mapToInt(RoomAvailabilityViewResponse::getAvailableRooms)
                .min()
                .orElse(0);
    }

    /**
     * Calculate average price from a list of view responses
     */
    @Named("calculateAveragePrice")
    default BigDecimal calculateAveragePrice(List<RoomAvailabilityViewResponse> roomTypeData) {
        if (roomTypeData == null || roomTypeData.isEmpty()) {
            return BigDecimal.ZERO;
        }
        return roomTypeData.stream()
                .map(RoomAvailabilityViewResponse::getPrice)
                .filter(java.util.Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add)
                .divide(BigDecimal.valueOf(roomTypeData.size()), 2, java.math.RoundingMode.HALF_UP);
    }

    /**
     * Check if room meets capacity requirements
     */
    @Named("meetsCapacityRequirement")
    default boolean meetsCapacityRequirement(List<RoomAvailabilityViewResponse> roomTypeData, int adults, int children) {
        if (roomTypeData == null || roomTypeData.isEmpty()) {
            return false;
        }
        return roomTypeData.get(0).getCapacity() >= (adults + children);
    }

    /**
     * Check if room has restrictions
     */
    @Named("hasRestrictions")
    default boolean hasRestrictions(List<RoomAvailabilityViewResponse> roomTypeData) {
        if (roomTypeData == null || roomTypeData.isEmpty()) {
            return false;
        }
        return roomTypeData.stream()
                .anyMatch(r -> r.getCta() != null && r.getCta() || r.getCtd() != null && r.getCtd());
    }

    /**
     * Check if room meets minimum length of stay requirement
     */
    @Named("meetsMinLosRequirement")
    default boolean meetsMinLosRequirement(List<RoomAvailabilityViewResponse> roomTypeData, int nights) {
        if (roomTypeData == null || roomTypeData.isEmpty()) {
            return false;
        }
        return roomTypeData.stream()
                .allMatch(r -> r.getMinLos() == null || nights >= r.getMinLos());
    }
}
