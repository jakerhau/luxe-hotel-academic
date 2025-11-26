package com.luxe.hotelbe.dto.response;

import lombok.Data;
import lombok.Builder;

@Data
@Builder
public class RatePlanResponse {
    private Long id;
    private String code;
    private String name;
    private String policyJson;
}
