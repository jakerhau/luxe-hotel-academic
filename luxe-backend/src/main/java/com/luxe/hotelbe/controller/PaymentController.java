package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.service.VnpayService;
import com.luxe.hotelbe.service.BookingService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import com.luxe.hotelbe.dto.response.PaymentResponse;

import java.io.IOException;

@RestController
@RequestMapping("/api/public/payment")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class PaymentController {

    VnpayService vnpayService;

    @PostMapping("/create-payment")
    public ApiResponse<String> createPayment(@RequestParam("amount") int orderTotal,
                                             @RequestParam("orderInfo") String orderInfo,
                                             HttpServletRequest request) {

        String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort();
        String vnpayUrl = vnpayService.buildPaymentUrl(orderTotal, orderInfo, baseUrl);


        return ApiResponse.<String>builder()
                .status(200)
                .result(vnpayUrl)
                .build();
    }


    @GetMapping("/callback")
    public void vnpayCallback(HttpServletRequest request, HttpServletResponse response) throws IOException {
        PaymentResponse paymentResult = vnpayService.callback(request);
        
        // Get orderInfo (holdId) from request params
        String orderInfo = request.getParameter("vnp_OrderInfo");
        String responseCode = request.getParameter("vnp_ResponseCode");
        
        // Frontend base URL
        String frontendUrl = "http://localhost:3030";
        
        if ("00".equals(responseCode) && "00".equals(paymentResult.getStatus())) {
            // Payment success - redirect to frontend callback with success params
            String redirectUrl = String.format("%s/payment/callback?success=true&holdId=%s&code=%s", 
                frontendUrl, orderInfo, responseCode);
            response.sendRedirect(redirectUrl);
        } else {
            // Payment failed - redirect to frontend with error
            String redirectUrl = String.format("%s/payment/callback?success=false&error=%s", 
                frontendUrl, responseCode);
            response.sendRedirect(redirectUrl);
        }
    }
}
