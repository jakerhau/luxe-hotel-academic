package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.time.LocalDate;

@Data
public class RestrictionResponse {
    private Long id;
    private Long hotelId;
    private Long roomTypeId;
    private String roomTypeName;
    private LocalDate date;
    private Integer minLos;
    private Integer maxLos;
    private Boolean cta;
    private Boolean ctd;
    private Boolean stopSellDirect;
    private Boolean stopSellOta;
    private Integer autoCloseThreshold;
    private String scope;
}
