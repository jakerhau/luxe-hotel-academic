package com.luxe.hotelbe.dto.response;

import lombok.Data;
import lombok.Builder;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
public class AvailableRoomTypeResponse {
    private Long roomTypeId;
    private String roomTypeName;
    private String description;
    private BigDecimal price;
    private String currency;
    private Integer capacity;
    private List<String> amenities;
    private List<String> imageUrls;
    private RatePlanResponse ratePlan;
    private Integer availableRooms;
    private Integer totalRooms;
    private Boolean isAvailable;
    private String checkinDate;
    private String checkoutDate;
    private Integer nights;
    private BigDecimal totalPrice;
}
