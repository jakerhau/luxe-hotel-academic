package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.request.RevenueUpdateItem;
import com.luxe.hotelbe.dto.request.RevenueUpdateRequest;
import com.luxe.hotelbe.dto.response.RevenueCalendarResponse;
import com.luxe.hotelbe.dto.response.RevenueCalendarDayResponse;
import com.luxe.hotelbe.entity.Inventory;
import com.luxe.hotelbe.entity.Rate;
import com.luxe.hotelbe.entity.Restriction;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.repository.InventoryRepository;
import com.luxe.hotelbe.repository.RateRepository;
import com.luxe.hotelbe.repository.RestrictionRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import com.luxe.hotelbe.service.RevenueService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
public class RevenueServiceImp implements RevenueService {
    RateRepository rateRepository;
    InventoryRepository inventoryRepository;
    RestrictionRepository restrictionRepository;
    RoomTypeRepository roomTypeRepository;

    @Transactional
    public List<RevenueCalendarDayResponse> getRevenueCalendar(Long hotelId, LocalDate startDate, LocalDate endDate){
        // Validate
        if (startDate == null || endDate == null || endDate.isBefore(startDate)) {
            return Collections.emptyList();
        }

        // Load room types in hotel
        List<RoomType> roomTypes = roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId);
        if (roomTypes.isEmpty()) {
            return Collections.emptyList();
        }

        List<Long> roomTypeIds = roomTypes.stream()
                .map(RoomType::getId)
                .toList();

        Long defaultRatePlanId = 1L;
        String scope = "ALL";

        // Load 3 tables
        List<Rate> rates = rateRepository.findRatesInRange(hotelId, roomTypeIds, defaultRatePlanId, startDate, endDate);
        List<Inventory> inventories = inventoryRepository.findInventoryInRange(hotelId, roomTypeIds, startDate, endDate);
        List<Restriction> restrictions = restrictionRepository.findRestrictionsInRange(hotelId, roomTypeIds, scope, startDate, endDate);

        // Index by (roomTypeId|date)
        Map<String, Rate> rateIndex = new HashMap<>();
        for (Rate r : rates) {
            String key = r.getRoomType().getId() + "|" + r.getDate();
            rateIndex.put(key, r);
        }

        Map<String, Inventory> inventoryIndex = new HashMap<>();
        for (Inventory inv : inventories) {
            String key = inv.getRoomType().getId() + "|" + inv.getDate();
            inventoryIndex.put(key, inv);
        }

        Map<String, Restriction> restrictionIndex = new HashMap<>();
        for (Restriction rs : restrictions) {
            String key = rs.getRoomType().getId() + "|" + rs.getDate();
            restrictionIndex.put(key, rs);
        }

        // Build calendar responses grouped by date
        List<RevenueCalendarDayResponse> result = new ArrayList<>();
        for (LocalDate d = startDate; !d.isAfter(endDate); d = d.plusDays(1)) {
            List<RevenueCalendarResponse> roomsForDate = new ArrayList<>();
            
            for (RoomType rt : roomTypes) {
                String key = rt.getId() + "|" + d;

                RevenueCalendarResponse item = new RevenueCalendarResponse();
                
                // Basic information
                item.setRoomTypeId(rt.getId());
                item.setRoomTypeName(rt.getName());

                // Rate information
                Rate r = rateIndex.get(key);
                if (r != null) {
                    item.setRate(r.getPrice());
                    item.setCurrency(r.getCurrency());
                }

                // Inventory information
                Inventory inv = inventoryIndex.get(key);
                if (inv != null) {
                    item.setInventory(inv.getAllotment());
                    // For now, assume all inventory is available (in real system, calculate from bookings)
                    item.setAvailable(inv.getAllotment());
                    item.setBooked(0);
                }

                // Restrictions
                Restriction rs = restrictionIndex.get(key);
                if (rs != null) {
                    item.setMinLos(rs.getMinLos());
                    item.setMaxLos(rs.getMaxLos());
                    item.setCta(rs.getCta());
                    item.setCtd(rs.getCtd());
                }

                roomsForDate.add(item);
            }

            // Create day response
            RevenueCalendarDayResponse dayResponse = new RevenueCalendarDayResponse();
            dayResponse.setDate(d);
            dayResponse.setRooms(roomsForDate);
            result.add(dayResponse);
        }

        return result;
    }

    @Transactional
    public void updateRevenue(Long hotelId, RevenueUpdateRequest request){
        for (RevenueUpdateItem item : request.getUpdates()) {
            LocalDate date = LocalDate.parse(item.getDate());
            Long roomTypeId = item.getRoomTypeId();

            if (item.getRate() != null) {
                rateRepository.upsertRate(hotelId, roomTypeId,
                        Optional.ofNullable(item.getRatePlanId()).orElse(1L),
                        date, item.getRate(), "VND");
            }

            if (item.getInventory() != null) {
                inventoryRepository.upsertInventory(hotelId, roomTypeId, date, item.getInventory());
            }

            if (item.getCta() != null || item.getCtd() != null || item.getMinLos() != null) {
                restrictionRepository.upsertRestriction(
                        hotelId, roomTypeId, date,
                        Optional.ofNullable(item.getScope()).orElse("ALL"),
                        item.getMinLos(), item.getMaxLos(),
                        item.getCta(), item.getCtd()
                );
            }
        }
    }

    


}
