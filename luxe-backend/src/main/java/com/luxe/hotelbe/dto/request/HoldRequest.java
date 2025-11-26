package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class HoldRequest {
    @NotNull(message = "Room type ID is required")
    private Long roomTypeId;
    
    @NotNull(message = "Rate plan ID is required")
    private Long ratePlanId;
    
    @NotNull(message = "Check-in date is required")
    @Pattern(regexp = "^\\d{4}-\\d{2}-\\d{2}$", message = "Check-in date must be in YYYY-MM-DD format")
    private String checkinDate;
    
    @NotNull(message = "Check-out date is required")
    @Pattern(regexp = "^\\d{4}-\\d{2}-\\d{2}$", message = "Check-out date must be in YYYY-MM-DD format")
    private String checkoutDate;
    
    @NotNull(message = "Quantity is required")
    @Min(value = 1, message = "Quantity must be at least 1")
    private Integer qty;
    
    // Optional package ID for future use
    private Long packageId;
}
