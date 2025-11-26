package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.UpdateRoomHousekeepingStatusRequest;
import com.luxe.hotelbe.dto.request.ReportMaintenanceRequest;
import com.luxe.hotelbe.dto.response.RoomHousekeepingStatusResponse;

import java.util.List;

public interface HousekeepingService {
    /**
     * Xem danh sách phòng cần dọn dẹp
     * Lấy các phòng có state AVAILABLE (sau khi checkout) cần dọn dẹp
     */
    List<RoomHousekeepingStatusResponse> getRoomsNeedingCleaning(Long hotelId);

    /**
     * Xem danh sách phòng cần inspection
     * Lấy các phòng cần kiểm tra chất lượng
     */
    List<RoomHousekeepingStatusResponse> getRoomsNeedingInspection(Long hotelId);

    /**
     * Cập nhật trạng thái dọn dẹp của phòng
     * Sau khi dọn dẹp xong, có thể chuyển sang OOO nếu cần bảo trì hoặc giữ AVAILABLE
     */
    RoomHousekeepingStatusResponse updateRoomHousekeepingStatus(Long hotelId, UpdateRoomHousekeepingStatusRequest request);

    /**
     * Báo cáo vấn đề bảo trì cho phòng
     * Tạo báo cáo và chuyển phòng sang OOO/OOS nếu cần
     */
    RoomHousekeepingStatusResponse reportMaintenanceIssue(Long hotelId, ReportMaintenanceRequest request);
}

