package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.UpdateRoomHousekeepingStatusRequest;
import com.luxe.hotelbe.dto.request.ReportMaintenanceRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RoomHousekeepingStatusResponse;
import com.luxe.hotelbe.service.HousekeepingService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/pms/housekeeping")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class HousekeepingController {

    HousekeepingService housekeepingService;

    /**
     * Xem danh sách phòng cần dọn dẹp
     */
    @GetMapping("/rooms/needing-cleaning")
    public ApiResponse<List<RoomHousekeepingStatusResponse>> getRoomsNeedingCleaning(
            @RequestParam Long hotelId) {
        List<RoomHousekeepingStatusResponse> rooms = housekeepingService.getRoomsNeedingCleaning(hotelId);
        return ApiResponse.<List<RoomHousekeepingStatusResponse>>builder()
                .status(200)
                .message("Rooms needing cleaning retrieved successfully")
                .result(rooms)
                .build();
    }

    /**
     * Xem danh sách phòng cần inspection
     */
    @GetMapping("/rooms/needing-inspection")
    public ApiResponse<List<RoomHousekeepingStatusResponse>> getRoomsNeedingInspection(
            @RequestParam Long hotelId) {
        List<RoomHousekeepingStatusResponse> rooms = housekeepingService.getRoomsNeedingInspection(hotelId);
        return ApiResponse.<List<RoomHousekeepingStatusResponse>>builder()
                .status(200)
                .message("Rooms needing inspection retrieved successfully")
                .result(rooms)
                .build();
    }

    /**
     * Cập nhật trạng thái dọn dẹp của phòng
     */
    @PutMapping("/rooms/status")
    public ApiResponse<RoomHousekeepingStatusResponse> updateRoomHousekeepingStatus(
            @RequestParam Long hotelId,
            @RequestBody UpdateRoomHousekeepingStatusRequest request) {
        RoomHousekeepingStatusResponse response = housekeepingService.updateRoomHousekeepingStatus(hotelId, request);
        return ApiResponse.<RoomHousekeepingStatusResponse>builder()
                .status(200)
                .message("Room housekeeping status updated successfully")
                .result(response)
                .build();
    }

    /**
     * Báo cáo vấn đề bảo trì cho phòng
     */
    @PostMapping("/rooms/maintenance")
    public ApiResponse<RoomHousekeepingStatusResponse> reportMaintenanceIssue(
            @RequestParam Long hotelId,
            @RequestBody ReportMaintenanceRequest request) {
        RoomHousekeepingStatusResponse response = housekeepingService.reportMaintenanceIssue(hotelId, request);
        return ApiResponse.<RoomHousekeepingStatusResponse>builder()
                .status(200)
                .message("Maintenance issue reported successfully")
                .result(response)
                .build();
    }
}

