package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ServiceRequestResponse {
    private Long id;
    private Long bookingId;
    private String bookingCode;
    private String customerNote;
    private String category;
    private String state;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private ServiceRequestAssignmentResponse assignment;
}

