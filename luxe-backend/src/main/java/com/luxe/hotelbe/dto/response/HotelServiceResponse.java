package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class HotelServiceResponse {
    private Long id;
    private Long hotelId;
    private String name;
    private String description;
    private String coverImage;
    private String status; // AVAILABLE, FULL, DISABLED
    private BigDecimal price;
    private String pricingModel; // PER_PERSON, PER_BOOKING, BUNDLE
    private Integer maxCapacity;
    private Double bookingDiscount; // Percentage discount when booking
    private Boolean isActive;
}
