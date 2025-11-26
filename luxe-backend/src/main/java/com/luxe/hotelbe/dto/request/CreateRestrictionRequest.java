package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class CreateRestrictionRequest {

    @NotNull(message = "Room type ID cannot be null")
    private Long roomTypeId;

    @NotNull(message = "Date cannot be null")
    @Pattern(regexp = "^\\d{4}-\\d{2}-\\d{2}$", message = "Date must be in YYYY-MM-DD format")
    private String date;

    @Min(value = 1, message = "Minimum length of stay must be at least 1")
    @Max(value = 30, message = "Minimum length of stay cannot exceed 30")
    private Integer minLos;

    @Min(value = 1, message = "Maximum length of stay must be at least 1")
    @Max(value = 30, message = "Maximum length of stay cannot exceed 30")
    private Integer maxLos;

    private Boolean cta;

    private Boolean ctd;

    private Boolean stopSellDirect = false;

    private Boolean stopSellOta = false;

    @Min(value = 0, message = "Auto close threshold must be non-negative")
    @Max(value = 100, message = "Auto close threshold cannot exceed 100")
    private Integer autoCloseThreshold;

    @NotNull(message = "Scope cannot be null")
    @Pattern(regexp = "^(ALL|DIRECT|OTA)$", message = "Scope must be ALL, DIRECT, or OTA")
    private String scope = "ALL";
}
