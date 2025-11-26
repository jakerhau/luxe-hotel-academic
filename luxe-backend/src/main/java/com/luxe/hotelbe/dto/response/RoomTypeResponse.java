package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class RoomTypeResponse {
    private Long id;
    private String code;
    private String name;
    private Integer capacity;
    private String description;
    private List<String> amenities;
    private String coverImage;
    private List<String> galleryImages;
    private Long hotelId;
    private PricingRange pricingRange;

    @Data
    public static class PricingRange {
        private BigDecimal minPrice;
        private BigDecimal maxPrice;
        private String currency;
    }
}
