package com.luxe.hotelbe.dto.request;

import lombok.Data;

/**
 *  + BookingRequest là request để tạo booking mới
 *  + holdId: ID của hold trước đó
 *  + guest: thông tin khách hàng
 *  + paymentToken: token thanh toán
 */

@Data
public class BookingRequest {
    private Long holdId;
    private GuestInfoRequest guest;
}
