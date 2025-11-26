package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RedeemTicketResponse {
    private Long redemptionId;
    private String qrToken;
    private String itemType;
    private String unit;
    private BigDecimal amount;
    private String location;
    private String note;
    private LocalDateTime redeemedAt;
    private String status;
    
    // Ticket info after redemption
    private BigDecimal remaining;
    private String ticketState;
}

