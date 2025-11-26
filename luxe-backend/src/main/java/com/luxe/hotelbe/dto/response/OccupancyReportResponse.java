package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OccupancyReportResponse {
    private DateRange dateRange;
    private Summary summary;
    @Builder.Default
    private List<DailyOccupancy> dailyData = new ArrayList<>();
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DateRange {
        private String startDate;
        private String endDate;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Summary {
        private Integer totalRooms;
        private Integer totalOccupiedRooms;
        private BigDecimal averageOccupancyRate;
        private Integer maxOccupancy;
        private Integer minOccupancy;
    }
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DailyOccupancy {
        private String date;
        private Integer totalRooms;
        private Integer occupiedRooms;
        private Integer availableRooms;
        private BigDecimal occupancyRate;
    }
}

