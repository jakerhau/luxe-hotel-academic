package com.luxe.hotelbe.dto.request;

import com.luxe.hotelbe.constant.State;

import lombok.Data;

@Data
public class UpdateRoomRequest {
    private Long roomTypeId;
    private String number;
    private String floor;
    private String entryCode;
    private State state;
}