package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.time.LocalDate;
import java.util.List;


@Data
public class RevenueCalendarDayResponse {
    private LocalDate date;
    private List<RevenueCalendarResponse> rooms;
}
