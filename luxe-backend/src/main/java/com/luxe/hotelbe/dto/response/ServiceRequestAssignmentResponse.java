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
public class ServiceRequestAssignmentResponse {
    private Long id;
    private Long staffUserId;
    private String staffName;
    private Integer priority;
    private LocalDateTime assignedAt;
    private LocalDateTime resolvedAt;
    private LocalDateTime slaDueAt;
}

