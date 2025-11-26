package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CheckoutRequest {
    // Có thể thêm các trường bổ sung sau như payment method, etc.
    String paymentMethod;
    String note;
}

