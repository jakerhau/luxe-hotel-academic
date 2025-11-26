package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class RateResponse {
    private Long id;
    private Long hotelId;
    private Long roomTypeId;
    private String roomTypeName;
    private Long ratePlanId;
    private String ratePlanName;
    private LocalDate date;
    private BigDecimal price;
    private String currency;
}
