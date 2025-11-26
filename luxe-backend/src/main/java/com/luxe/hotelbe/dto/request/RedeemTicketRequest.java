package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class RedeemTicketRequest {
    @NotBlank(message = "QR token is required")
    private String qrToken;
    
    private String location;
    
    private String note;
}

