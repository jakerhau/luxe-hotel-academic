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
public class OutletSaleResponse {
    /**
     * Response cho sale transaction
     */
    private Long id;
    private Long bookingId;
    private Long folioId;
    private String serviceType;
    private String description;
    private BigDecimal amount;
    private BigDecimal qty;
    private Boolean chargeToRoom;
    private String paymentStatus; // PAID, CHARGED
    private LocalDateTime transactionDate;
}

