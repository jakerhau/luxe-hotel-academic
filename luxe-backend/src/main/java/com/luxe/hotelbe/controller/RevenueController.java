package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.RevenueUpdateRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RevenueCalendarDayResponse;
import com.luxe.hotelbe.service.RevenueService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/hotels/{hotelId}/revenue")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class RevenueController {

    RevenueService revenueService;

    @GetMapping("/calendar")
    public ApiResponse<?> getCalendar(@PathVariable Long hotelId,
                                      @RequestParam("start_date") String startDate,
                                      @RequestParam("end_date") String endDate
    ) {
        return ApiResponse.<List<RevenueCalendarDayResponse>>builder()
                .result(revenueService.getRevenueCalendar(hotelId, LocalDate.parse(startDate), LocalDate.parse(endDate)))
                .message("Revenue calendar fetched successfully")
                .status(200)
                .build();
    }

    @PostMapping("/update")
    public ApiResponse<?> updateRevenue(@RequestParam Long hotelId,
                                        @RequestBody RevenueUpdateRequest request){
        revenueService.updateRevenue(hotelId, request);
        return ApiResponse.builder()
                .status(200)
                .message("Revenue updated successfully")
                .build();
    }
}
