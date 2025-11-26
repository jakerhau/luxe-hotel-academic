package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class HotelSearchResponse {
    private Long hotelId;
    private String hotelName;
    private String city;
    private String coverImage;
    @Builder.Default
    private List<String> amenities = new ArrayList<>();
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RoomInfo {
        private Long roomTypeId;
        private String name;
        private Integer capacity;
        private BigDecimal pricePerNight;
        private String currency;
        private Integer availableRooms;
        private String coverImage;
    }
    
    @Builder.Default
    private List<RoomInfo> rooms = new ArrayList<>();
}

