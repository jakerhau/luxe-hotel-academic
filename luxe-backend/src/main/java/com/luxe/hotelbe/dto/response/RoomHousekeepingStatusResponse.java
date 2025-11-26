package com.luxe.hotelbe.dto.response;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class RoomHousekeepingStatusResponse {
    private Long roomId;
    private String roomNumber;
    private String currentStatus;
    private String lastCleanedDate;
    private String notes;
    private boolean needsCleaning;
    private boolean needsInspection;
    private Long hotelId;
}

