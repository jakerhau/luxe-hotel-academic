package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.OccupancyReportResponse;
import com.luxe.hotelbe.dto.response.RevenueReportResponse;
import com.luxe.hotelbe.service.ReportService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;


@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class ManagerController {
    
    ReportService reportService;
    
    /**
     * Xem báo cáo về tỷ lệ lấp đầy phòng theo ngày, tuần, tháng để đánh giá hiệu quả kinh doanh
     * Example: /api/admin/report/occupancy?start_date=2025-01-01&end_date=2025-01-31
     */
    @GetMapping("/report/occupancy")
    public ApiResponse<OccupancyReportResponse> getOccupancyReport(
            @RequestParam("start_date") String startDate,
            @RequestParam("end_date") String endDate
    ) {
        Long hotelId = getHotelIdFromUser();
        LocalDate start = LocalDate.parse(startDate);
        LocalDate end = LocalDate.parse(endDate);
        
        return ApiResponse.<OccupancyReportResponse>builder()
                .status(200)
                .message("Occupancy report retrieved successfully")
                .result(reportService.getOccupancyReport(hotelId, start, end))
                .build();
    }

    /**
     * Xem báo cáo tổng doanh thu thu được trong một khoảng thời gian nhất định
     * Example: /api/admin/report/revenue?start_date=2025-01-01&end_date=2025-01-31
     */
    @GetMapping("/report/revenue")
    public ApiResponse<RevenueReportResponse> getRevenueReport(
            @RequestParam("start_date") String startDate,
            @RequestParam("end_date") String endDate
    ) {
        Long hotelId = getHotelIdFromUser();
        LocalDate start = LocalDate.parse(startDate);
        LocalDate end = LocalDate.parse(endDate);
        
        return ApiResponse.<RevenueReportResponse>builder()
                .status(200)
                .message("Revenue report retrieved successfully")
                .result(reportService.getRevenueReport(hotelId, start, end))
                .build();
    }
    
    private Long getHotelIdFromUser() {
        // Get current user's hotel ID from JWT
        // For now, return 1L as default. In production, extract from user context
        return 1L;
    }
}
