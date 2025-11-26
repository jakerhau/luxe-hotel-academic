package com.luxe.hotelbe.dto.response;

import java.math.BigDecimal;

import lombok.Data;

@Data
public class BookingResponse {
    private Long id;
    private String code;
    private Long hotelId;
    private String hotelName;
    private String hotelContactPhone;
    private String hotelContactEmail;
    private Long roomTypeId;
    private String roomTypeName;
    private Long ratePlanId;
    private String ratePlanName;
    private String packageName;
    private Integer qty;
    private Integer adults;
    private Integer children;
    private String state = "RESERVED";
    private String currency = "VND";
    private BigDecimal totalPrice;
    private String checkinDate;
    private String checkoutDate;
    private String guestName;
    private String guestPhone;
    private String guestEmail;
    private HotelServiceInfo service; // Single service from booking
    
    @Data
    public static class HotelServiceInfo {
        private Long id;
        private String name;
        private String description;
        private String coverImage;
        private BigDecimal price;
        private String category;
    }
}
