package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CreateServiceRequestRequest {
    @NotNull(message = "Booking ID is required")
    private Long bookingId;
    
    @NotBlank(message = "Category is required")
    private String category; // e.g., "HK", "MAINTENANCE", "ROOM_SERVICE"
    
    @NotBlank(message = "Customer note is required")
    private String customerNote;
}

