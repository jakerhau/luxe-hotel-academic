package com.luxe.hotelbe.dto;

import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO for updating an existing Hotel Service
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UpdateHotelServiceDto {
    
    @Size(min = 3, max = 200, message = "Service name must be between 3 and 200 characters")
    private String name;
    
    @Size(max = 2000, message = "Description must not exceed 2000 characters")
    private String description;
    
    private String coverImage;
    
    @Pattern(regexp = "^(AVAILABLE|FULL|DISABLED)$", message = "Status must be AVAILABLE, FULL, or DISABLED")
    private String status;
    
    @DecimalMin(value = "0.0", inclusive = true, message = "Price must be non-negative")
    private BigDecimal price;
    
    @Pattern(regexp = "^(PER_PERSON|PER_BOOKING|BUNDLE)$", message = "Pricing model must be PER_PERSON, PER_BOOKING, or BUNDLE")
    private String pricingModel;
    
    @Min(value = 1, message = "Max capacity must be at least 1")
    private Integer maxCapacity;
    
    @DecimalMin(value = "0.0", inclusive = true, message = "Booking discount must be non-negative")
    @DecimalMax(value = "100.0", inclusive = true, message = "Booking discount must not exceed 100")
    private BigDecimal bookingDiscount;
}
