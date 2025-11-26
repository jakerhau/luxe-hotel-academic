package com.luxe.hotelbe.constant;

/**
 * ServiceRequestState - Trạng thái của yêu cầu dịch vụ
 * 
 * OPEN: Yêu cầu mới được tạo, chưa được phân công
 * IN_PROGRESS: Đã được phân công và đang xử lý
 * RESOLVED: Đã hoàn thành xử lý
 * CANCELLED: Đã bị hủy
 */
public enum ServiceRequestState {
    OPEN,           // Mở
    IN_PROGRESS,    // Đang xử lý
    RESOLVED,       // Đã hoàn thành
    CANCELLED       // Đã hủy
}

