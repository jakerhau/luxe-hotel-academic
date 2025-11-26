package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.response.PaymentResponse;
import jakarta.servlet.http.HttpServletRequest;

import java.util.Map;

public interface VnpayService {
    public String buildPaymentUrl(int total, String orderInfor, String urlReturn);
    public PaymentResponse callback(HttpServletRequest request);

}
