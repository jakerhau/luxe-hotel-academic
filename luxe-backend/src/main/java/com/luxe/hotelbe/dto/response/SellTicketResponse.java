package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SellTicketResponse {
    
    private Long transactionId; // FolioLine ID
    private String serviceName;
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal totalAmount;
    private String paymentType; // CASH or FOLIO
    private String roomNumber;
    private String bookingCode;
    private List<String> ticketCodes; // QR codes for tickets
    private String message;
}
