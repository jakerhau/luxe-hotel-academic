package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SellTicketRequest {
    
    @NotNull(message = "Service ID is required")
    private Long serviceId;
    
    @NotNull(message = "Quantity is required")
    @Min(value = 1, message = "Quantity must be at least 1")
    private Integer quantity;
    
    @NotNull(message = "Payment type is required")
    private String paymentType; // "CASH" hoặc "FOLIO"
    
    // For CASH payment
    private String roomNumber; // Optional - for reference
    
    // For FOLIO payment
    private String cardCode; // Card code to read room number
    private Long bookingId; // Or provide booking ID directly
}
