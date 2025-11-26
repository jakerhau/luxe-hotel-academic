package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UpdateServiceRequestStatusRequest {
    @NotBlank(message = "State is required")
    private String state; // "OPEN", "IN_PROGRESS", "RESOLVED", "CANCELLED"
}

