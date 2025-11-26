package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.response.OccupancyReportResponse;
import com.luxe.hotelbe.dto.response.RevenueReportResponse;
import com.luxe.hotelbe.entity.BookingRoom;
import com.luxe.hotelbe.entity.Inventory;
import com.luxe.hotelbe.entity.Payment;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.ReportService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class ReportServiceImp implements ReportService {

    InventoryRepository inventoryRepository;
    BookingRoomRepository bookingRoomRepository;
    PaymentRepository paymentRepository;
    RoomTypeRepository roomTypeRepository;

    @Override
    @Transactional(readOnly = true)
    public OccupancyReportResponse getOccupancyReport(Long hotelId, LocalDate startDate, LocalDate endDate) {
        log.info("Generating occupancy report for hotel {} from {} to {}", hotelId, startDate, endDate);

        // Get all active room types for this hotel
        List<RoomType> roomTypes = roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId);
        List<Long> roomTypeIds = roomTypes.stream().map(RoomType::getId).collect(Collectors.toList());

        // Get inventory for the date range
        List<Inventory> inventories = inventoryRepository.findInventoryInRange(hotelId, roomTypeIds, startDate, endDate);

        List<OccupancyReportResponse.DailyOccupancy> dailyData = new ArrayList<>();
        int totalOccupiedSum = 0;
        int totalRoomsSum = 0;
        int maxOccupancy = 0;
        int minOccupancy = Integer.MAX_VALUE;

        // Process each day in the range
        LocalDate currentDate = startDate;
        while (!currentDate.isAfter(endDate)) {
            final LocalDate date = currentDate;
            // Count total rooms from inventory
            int totalRooms = inventories.stream()
                    .filter(inv -> inv.getDate().equals(date))
                    .mapToInt(Inventory::getAllotment)
                    .sum();

            // Count occupied rooms from booking rooms
            List<BookingRoom> occupiedRooms = bookingRoomRepository.findOccupiedRoomsForHotelOnDate(hotelId, date);
            int occupiedRoomsCount = occupiedRooms.size();

            // Calculate occupancy rate
            BigDecimal occupancyRate = totalRooms > 0
                    ? BigDecimal.valueOf(occupiedRoomsCount * 100.0 / totalRooms).setScale(2, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;

            int availableRooms = totalRooms - occupiedRoomsCount;

            OccupancyReportResponse.DailyOccupancy dailyOccupancy = OccupancyReportResponse.DailyOccupancy.builder()
                    .date(date.toString())
                    .totalRooms(totalRooms)
                    .occupiedRooms(occupiedRoomsCount)
                    .availableRooms(availableRooms)
                    .occupancyRate(occupancyRate)
                    .build();

            dailyData.add(dailyOccupancy);

            totalOccupiedSum += occupiedRoomsCount;
            totalRoomsSum += totalRooms;
            maxOccupancy = Math.max(maxOccupancy, occupiedRoomsCount);
            if (totalRooms > 0) {
                minOccupancy = Math.min(minOccupancy, occupiedRoomsCount);
            }
            
            currentDate = currentDate.plusDays(1);
        }

        // Calculate averages
        int daysCount = (int) java.time.temporal.ChronoUnit.DAYS.between(startDate, endDate) + 1;
        BigDecimal averageOccupancyRate = daysCount > 0
                ? BigDecimal.valueOf(totalOccupiedSum * 100.0 / totalRoomsSum).setScale(2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        // Build summary
        OccupancyReportResponse.Summary summary = OccupancyReportResponse.Summary.builder()
                .totalRooms(totalRoomsSum)
                .totalOccupiedRooms(totalOccupiedSum)
                .averageOccupancyRate(averageOccupancyRate)
                .maxOccupancy(maxOccupancy)
                .minOccupancy(minOccupancy == Integer.MAX_VALUE ? 0 : minOccupancy)
                .build();

        // Build response
        OccupancyReportResponse.DateRange dateRange = OccupancyReportResponse.DateRange.builder()
                .startDate(startDate.toString())
                .endDate(endDate.toString())
                .build();

        return OccupancyReportResponse.builder()
                .dateRange(dateRange)
                .summary(summary)
                .dailyData(dailyData)
                .build();
    }

    @Override
    @Transactional(readOnly = true)
    public RevenueReportResponse getRevenueReport(Long hotelId, LocalDate startDate, LocalDate endDate) {
        log.info("Generating revenue report for hotel {} from {} to {}", hotelId, startDate, endDate);

        // Convert LocalDate to LocalDateTime for query
        LocalDateTime startDateTime = LocalDateTime.of(startDate, LocalTime.MIN);
        LocalDateTime endDateTime = LocalDateTime.of(endDate, LocalTime.MAX);

        // Get all payments in the date range
        List<Payment> payments = paymentRepository.findByCreatedAtBetween(startDateTime, endDateTime);

        // Filter payments by hotel (through booking)
        List<Payment> hotelPayments = payments.stream()
                .filter(p -> p.getBooking() != null && p.getBooking().getHotel().getId().equals(hotelId))
                .filter(p -> "CAPTURED".equals(p.getStatus()) || "AUTHORIZED".equals(p.getStatus()))
                .collect(Collectors.toList());

        List<RevenueReportResponse.DailyRevenue> dailyData = new ArrayList<>();
        BigDecimal totalRevenue = BigDecimal.ZERO;
        BigDecimal maxDailyRevenue = BigDecimal.ZERO;
        BigDecimal minDailyRevenue = BigDecimal.valueOf(Long.MAX_VALUE);

        // Group by date
        LocalDate currentDate = startDate;
        while (!currentDate.isAfter(endDate)) {
            final LocalDate date = currentDate;
            LocalDateTime dayStart = LocalDateTime.of(date, LocalTime.MIN);
            LocalDateTime dayEnd = LocalDateTime.of(date, LocalTime.MAX);

            List<Payment> dayPayments = hotelPayments.stream()
                    .filter(p -> !p.getCreatedAt().isBefore(dayStart) && !p.getCreatedAt().isAfter(dayEnd))
                    .collect(Collectors.toList());

            BigDecimal dayRevenue = dayPayments.stream()
                    .map(Payment::getAmount)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            RevenueReportResponse.DailyRevenue dailyRevenue = RevenueReportResponse.DailyRevenue.builder()
                    .date(date.toString())
                    .revenue(dayRevenue.setScale(2, RoundingMode.HALF_UP))
                    .bookings(dayPayments.size())
                    .build();

            dailyData.add(dailyRevenue);

            totalRevenue = totalRevenue.add(dayRevenue);
            maxDailyRevenue = maxDailyRevenue.max(dayRevenue);
            if (dayRevenue.compareTo(BigDecimal.ZERO) > 0) {
                minDailyRevenue = minDailyRevenue.min(dayRevenue);
            }
            
            currentDate = currentDate.plusDays(1);
        }

        // Calculate averages
        int totalBookings = hotelPayments.size();
        BigDecimal averageRevenuePerBooking = totalBookings > 0
                ? totalRevenue.divide(BigDecimal.valueOf(totalBookings), 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        // Build summary
        RevenueReportResponse.Summary summary = RevenueReportResponse.Summary.builder()
                .totalRevenue(totalRevenue.setScale(2, RoundingMode.HALF_UP))
                .currency("VND")
                .totalBookings(totalBookings)
                .averageRevenuePerBooking(averageRevenuePerBooking)
                .maxDailyRevenue(maxDailyRevenue.setScale(2, RoundingMode.HALF_UP))
                .minDailyRevenue(minDailyRevenue.equals(BigDecimal.valueOf(Long.MAX_VALUE)) ? BigDecimal.ZERO : minDailyRevenue.setScale(2, RoundingMode.HALF_UP))
                .build();

        // Build response
        RevenueReportResponse.DateRange dateRange = RevenueReportResponse.DateRange.builder()
                .startDate(startDate.toString())
                .endDate(endDate.toString())
                .build();

        return RevenueReportResponse.builder()
                .dateRange(dateRange)
                .summary(summary)
                .dailyData(dailyData)
                .build();
    }
}

