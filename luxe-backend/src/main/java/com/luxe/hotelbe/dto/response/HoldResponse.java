package com.luxe.hotelbe.dto.response;

import lombok.Data;
import lombok.Builder;

@Data
@Builder
public class HoldResponse {
    private Long holdId;
    private String token;
    private String roomTypeName;
    private String ratePlanName;
    private String checkinDate;
    private String checkoutDate;
    private String packageName;
    private Integer qty;
    private String expiresAt;
    private Long hotelId;
    private String hotelName;
}
