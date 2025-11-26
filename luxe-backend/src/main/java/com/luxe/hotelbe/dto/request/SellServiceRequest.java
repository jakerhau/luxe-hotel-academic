package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SellServiceRequest {
    /**
     * Request để bán dịch vụ từ Outlet
     * - roomNumber: Số phòng
     * - cardCode: Mã thẻ từ
     * - serviceType: Loại dịch vụ (RESTAURANT, SPA, LAUNDRY, etc.)
     * - description: Mô tả
     * - amount: Số tiền
     * - qty: Số lượng
     * - chargeToRoom: true nếu ghi nợ vào phòng, false nếu thanh toán ngay
     */
    @NotBlank(message = "Either roomNumber or cardCode is required")
    private String roomNumber;
    
    private String cardCode;
    
    @NotBlank(message = "Service type is required")
    private String serviceType; // RESTAURANT, SPA, LAUNDRY, etc.
    
    @NotBlank(message = "Description is required")
    private String description;
    
    @NotNull(message = "Amount is required")
    private BigDecimal amount;
    
    @lombok.Builder.Default
    private BigDecimal qty = BigDecimal.ONE;
    
    @lombok.Builder.Default
    private Boolean chargeToRoom = false; // false = trả tiền ngay, true = ghi nợ vào phòng
}

