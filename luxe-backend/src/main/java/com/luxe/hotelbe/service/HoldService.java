package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.HoldRequest;
import com.luxe.hotelbe.dto.response.HoldResponse;

public interface HoldService {
    
    /**
     * Hold room for customer
     * Giữ phòng cho khách hàng
     */
    HoldResponse holdRoom(Long hotelId, HoldRequest request);
    
    /**
     * Get hold by token
     * Lấy thông tin hold theo token
     */
    HoldResponse getHoldByToken(String token);
    
    /**
     * Release hold (cancel hold)
     * Hủy hold
     */
    void releaseHold(String token);
    
    /**
     * Check if hold is valid
     * Kiểm tra hold có hợp lệ không
     */
    boolean isHoldValid(String token);
    
    /**
     * Clean up expired holds (scheduled method)
     * Dọn dẹp các hold đã hết hạn
     */
    void cleanupExpiredHolds();
}