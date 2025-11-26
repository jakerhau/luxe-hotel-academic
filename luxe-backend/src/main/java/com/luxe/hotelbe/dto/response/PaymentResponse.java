package com.luxe.hotelbe.dto.response;

import lombok.Data;

@Data
public class PaymentResponse {
    private String status;
    private String message;
    private String paymentUrl;
}