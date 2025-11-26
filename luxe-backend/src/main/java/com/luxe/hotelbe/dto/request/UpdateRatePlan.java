package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class UpdateRatePlan {
    @NotBlank(message = "Rate plan code is required")
    private String code;
    
    @NotBlank(message = "Rate plan name is required")
    private String name;
    
    @NotNull(message = "Policy JSON is required")
    private String policyJson;
}
