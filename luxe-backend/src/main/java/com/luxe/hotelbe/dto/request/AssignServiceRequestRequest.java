package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AssignServiceRequestRequest {
    @NotNull(message = "Staff user ID is required")
    private Long staffUserId;
    
    @Min(value = 1, message = "Priority must be at least 1")
    @lombok.Builder.Default
    private Integer priority = 3; // 1 highest priority
    
    private Integer slaHours; // SLA in hours (optional)
}

