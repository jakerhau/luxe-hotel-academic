package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class ReportMaintenanceRequest {
    private Long roomId;
    private String issueDescription;
    private String priority; // LOW, MEDIUM, HIGH, URGENT
    private String estimatedDate;
    private String notes;
}

