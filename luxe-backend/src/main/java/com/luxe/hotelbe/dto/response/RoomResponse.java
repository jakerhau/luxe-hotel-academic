package com.luxe.hotelbe.dto.response;

import com.luxe.hotelbe.constant.State;
import lombok.Data;

@Data 
public class RoomResponse {
    private Long id;
    private String number;
    private String state;
    private String floor;
    private String entryCode;

    private Long hotelId;
    private String hotelName;

    private Long roomTypeId;
    private String roomTypeName;
    private String roomTypeCode;
}