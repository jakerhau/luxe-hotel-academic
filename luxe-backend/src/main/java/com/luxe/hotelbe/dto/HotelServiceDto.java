package com.luxe.hotelbe.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO for Hotel Service response
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HotelServiceDto {
    
    private Long id;
    private Long hotelId;
    private String name;
    private String description;
    private String coverImage;
    private String status;
    private BigDecimal price;
    private String pricingModel;
    private Integer maxCapacity;
    private BigDecimal bookingDiscount;
    private Boolean isActive;
}
