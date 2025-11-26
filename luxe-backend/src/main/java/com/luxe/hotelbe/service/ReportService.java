package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.response.OccupancyReportResponse;
import com.luxe.hotelbe.dto.response.RevenueReportResponse;

import java.time.LocalDate;

public interface ReportService {
    OccupancyReportResponse getOccupancyReport(Long hotelId, LocalDate startDate, LocalDate endDate);
    RevenueReportResponse getRevenueReport(Long hotelId, LocalDate startDate, LocalDate endDate);
}

