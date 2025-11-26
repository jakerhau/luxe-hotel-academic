package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class CreateRateRequest {
    @NotNull(message = "Room type ID is required")
    private Long roomTypeId;
    
    @NotNull(message = "Rate plan ID is required")
    private Long ratePlanId;
    
    @NotNull(message = "Date is required")
    private LocalDate date;
    
    @NotNull(message = "Price is required")
    @DecimalMin(value = "0.0", inclusive = false, message = "Price must be greater than 0")
    private BigDecimal price;
    
    @Pattern(regexp = "^[A-Z]{3}$", message = "Currency must be a valid 3-letter code")
    private String currency = "VND";
}
