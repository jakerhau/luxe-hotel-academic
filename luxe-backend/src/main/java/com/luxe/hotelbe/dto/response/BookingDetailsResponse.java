package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BookingDetailsResponse {
    private Long id;
    private String bookingCode;
    private String status;
    private LocalDate checkInDate;
    private LocalDate checkOutDate;
    private Integer numberOfNights;
    private BigDecimal totalAmount;
    private String currency;
    private String createdAt; // Changed to String for consistency
    
    // Room information
    private RoomInfo room;
    
    // Hotel information
    private HotelInfo hotel;
    
    // Guest information
    private List<GuestInfo> guests;
    
    // Folio lines (charges/payments)
    private List<FolioLineInfo> folioLines;
    
    // Room assignment
    private String assignedRoomNumber;
    
    // Package/Service
    private ServiceInfo service;
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RoomInfo {
        private Long id;
        private String name;
        private String code;
        private Integer capacity;
        private BigDecimal pricePerNight;
        private String coverImage;
        private List<String> amenities;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class HotelInfo {
        private Long id;
        private String name;
        private String address;
        private String city;
        private String contactPhone;
        private String contactEmail;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class GuestInfo {
        private Long id;
        private String fullName;
        private String role;
        private String note;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FolioLineInfo {
        private Long id;
        private String lineType;
        private LocalDate date;
        private String description;
        private BigDecimal quantity;
        private BigDecimal unitPrice;
        private BigDecimal amount;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ServiceInfo {
        private Long id;
        private String name;
        private String description;
        private BigDecimal price;
        private String category;
        private String coverImage;
    }
}
