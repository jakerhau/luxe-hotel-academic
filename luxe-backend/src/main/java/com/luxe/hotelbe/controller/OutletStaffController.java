package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.LookupRoomRequest;
import com.luxe.hotelbe.dto.request.SellServiceRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.OutletLookupResponse;
import com.luxe.hotelbe.dto.response.OutletSaleResponse;
import com.luxe.hotelbe.service.OutletStaffService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

/**
 * OutletStaffController - Controller for outlet staff operations
 * 
 * This controller handles:
 * - Looking up guest information by room number or card code
 * - Selling services (restaurant, spa, laundry, etc.)
 * - Processing payments (cash/card or charge to room)
 */
@RestController
@RequestMapping("/api/pms/outlet-staff")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class OutletStaffController {

    OutletStaffService outletStaffService;

    /**
     * Tra cứu phòng của khách
     * - Qua mã phòng: Số phòng (ví dụ: "101")
     * - Qua thẻ từ: Mã thẻ (ví dụ: "CARD123")
     */
    @PostMapping("/lookup-room")
    public ApiResponse<OutletLookupResponse> lookupRoom(@RequestBody LookupRoomRequest request) {
        OutletLookupResponse response = outletStaffService.lookupRoom(request);
        return ApiResponse.<OutletLookupResponse>builder()
                .status(200)
                .message("Room lookup successful")
                .result(response)
                .build();
    }

    /**
     * Bán dịch vụ/Vé cho khách
     * - Thanh toán ngay: Khách trả tiền mặt (hoặc thẻ)
     * - Ghi nợ vào phòng: Sử dụng thẻ phòng để ghi nợ chi phí vào Folio
     */
    @PostMapping("/sell-service")
    public ApiResponse<OutletSaleResponse> sellService(@RequestBody SellServiceRequest request) {
        OutletSaleResponse response = outletStaffService.sellService(request);
        return ApiResponse.<OutletSaleResponse>builder()
                .status(200)
                .message("Service sold successfully")
                .result(response)
                .build();
    }
}
