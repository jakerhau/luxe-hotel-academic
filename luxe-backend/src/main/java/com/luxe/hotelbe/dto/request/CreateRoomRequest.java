package com.luxe.hotelbe.dto.request;

import lombok.Data;

@Data
public class CreateRoomRequest {
    private Long roomTypeId;
    private String number;
    private String floor;
    private String entryCode;
}