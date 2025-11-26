package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.time.LocalDate;

@Data
public class InventoryResponse {
    private Long id;
    private Long hotelId;
    private Long roomTypeId;
    private String roomTypeName;
    private LocalDate date;
    private Integer allotment;
    private Integer available;
    private Integer booked;
}
