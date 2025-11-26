package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class RevenueCalendarResponse {
    private Long roomTypeId;
    private String roomTypeName;
    private BigDecimal rate;
    private String currency;
    private Integer inventory;
    private Integer available;
    private Integer booked;
    private Integer minLos;
    private Integer maxLos;
    private Boolean cta;
    private Boolean ctd;
}
