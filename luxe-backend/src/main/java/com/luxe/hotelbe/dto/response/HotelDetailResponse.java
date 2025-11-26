package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.util.List;

@Data
public class HotelDetailResponse {
    // Hotel information
    private HotelResponse hotel;
    
    // Room types with pricing information
    private List<RoomTypeWithPricing> roomTypes;
    
    // Hotel services offered by hotel
    private List<HotelServiceResponse> hotelServices;
    
    @Data
    public static class RoomTypeWithPricing {
        private Long id;
        private String code;
        private String name;
        private Integer capacity;
        private String description;
        private List<String> amenities;
        private String coverImage;
        private List<String> galleryImages;
        
        // Pricing range
        private PricingRange pricingRange;
        
        // Rate plans available
        private List<RatePlanInfo> ratePlans;
    }
    
    @Data
    public static class PricingRange {
        private java.math.BigDecimal minPrice;
        private java.math.BigDecimal maxPrice;
        private String currency;
    }
    
    @Data
    public static class RatePlanInfo {
        private Long id;
        private String code;
        private String name;
        private String policyJson;
    }
}

