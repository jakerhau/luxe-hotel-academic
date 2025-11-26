package com.luxe.hotelbe.dto.response;

import lombok.*;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class BookingListResponse {
    Long id;
    String bookingCode;
    String status;
    
    // Room Type info
    String roomTypeName;
    String roomTypeCode;
    
    // Hotel info
    String hotelName;
    
    // Dates
    LocalDate checkInDate;
    LocalDate checkOutDate;
    Integer numberOfNights;
    
    // Guest info
    Integer numberOfGuests;
    
    // Payment
    Double totalAmount;
    String paymentStatus;
    
    // Metadata
    LocalDateTime createdAt;
}
