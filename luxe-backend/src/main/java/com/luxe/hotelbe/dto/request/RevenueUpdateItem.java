package com.luxe.hotelbe.dto.request;

import lombok.Data;

import java.math.BigDecimal;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

@Data
public class RevenueUpdateItem {

    @NotNull(message = "Date cannot be null")
    @Pattern(regexp = "^\\d{4}-\\d{2}-\\d{2}$", message = "Date must be in YYYY-MM-DD format")
    private String date;
    private Long roomTypeId;

    @NotNull(message = "Rate plan ID cannot be null")
    private Long ratePlanId;

    @DecimalMin(value = "0.0", inclusive = false, message = "Rate must be greater than 0")
    private BigDecimal rate;
    private Integer inventory;
    private Boolean cta;
    private Boolean ctd;
    private Integer minLos;
    private Integer maxLos;
    private String scope;
}
