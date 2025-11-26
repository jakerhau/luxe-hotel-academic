package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.RevenueUpdateRequest;
import com.luxe.hotelbe.dto.response.RevenueCalendarDayResponse;

import java.time.LocalDate;
import java.util.List;

public interface RevenueService {
    public List<RevenueCalendarDayResponse> getRevenueCalendar(Long hotelId, LocalDate startDate, LocalDate endDate);
    public void updateRevenue(Long hotelId, RevenueUpdateRequest request);
}
