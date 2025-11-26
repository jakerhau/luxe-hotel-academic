package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RoomTypeDetailResponse {
    // Basic room type information
    private Long id;
    private String code;
    private String name;
    private Integer capacity;
    private String description;
    private List<String> amenities;
    private String coverImage;
    private List<String> galleryImages;
    
    // Pricing information
    private PricingRange pricingRange;
    
    // Rate plans available
    private List<RatePlanInfo> ratePlans;
    
    // Availability information
    private Integer totalRooms;
    private Integer availableRooms;
    
    // Packages available at hotel
    private List<PackageInfo> packages;
    
    // Hotel information
    private HotelInfo hotel;
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PricingRange {
        private BigDecimal minPrice;
        private BigDecimal maxPrice;
        private String currency;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RatePlanInfo {
        private Long id;
        private String code;
        private String name;
        private String policyJson;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PackageInfo {
        private Long id;
        private String code;
        private String name;
        private String description;
        private String pricingModel;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class HotelInfo {
        private Long id;
        private String name;
        private String city;
        private String address;
        private String contactPhone;
        private String contactEmail;
        private String coverImage;
        private List<String> amenities;
        private List<ServiceInfo> services;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ServiceInfo {
        private Long id;
        private String name;
        private String description;
        private String coverImage;
        private String status;
        private BigDecimal price;
        private String pricingModel;
        private Integer maxCapacity;
        private BigDecimal bookingDiscount;
    }
}

