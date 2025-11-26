package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
public class CreateInventoryRequest {
    @NotNull(message = "Room Type ID is required")
    private Long roomTypeId;

    @NotNull(message = "Date is required")
    @Pattern(regexp = "^\\d{4}-\\d{2}-\\d{2}$", message = "Date must be in YYYY-MM-DD format")
    private String date;

    @NotNull(message = "Allotment is required")
    @Min(value = 0, message = "Allotment must be non-negative")
    @Max(value = 999, message = "Allotment cannot exceed 999")
    private Integer allotment;
}
