package com.luxe.hotelbe.service;

import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class InventorySeederService {

    private final RoomTypeRepository roomTypeRepository;
    private final InventoryRepository inventoryRepository;
    private final RateRepository rateRepository;
    private final RatePlanRepository ratePlanRepository;
    private final HotelRepository hotelRepository;

    private static final int DAYS_TO_SEED = 90; // Seed 90 days ahead
    private static final String STANDARD_RATE_CODE = "STD";
    private static final String WALKIN_RATE_CODE = "WALKIN";

    /**
     * Automatically runs when application is ready
     * Seeds inventory and rates for the next 90 days if not exists
     */
    @EventListener(ApplicationReadyEvent.class)
    @Transactional
    public void seedInventoryOnStartup() {
        log.info("=".repeat(60));
        log.info("Starting Inventory Seeder Service...");
        log.info("=".repeat(60));

        try {
            // Seed inventory for all hotels and room types
            List<Hotel> hotels = hotelRepository.findAll();
            if (hotels.isEmpty()) {
                log.warn("No hotels found in database. Skipping inventory seeding.");
                return;
            }

            for (Hotel hotel : hotels) {
                seedInventoryForHotel(hotel);
            }

            log.info("=".repeat(60));
            log.info("Inventory Seeder Service completed successfully!");
            log.info("=".repeat(60));

        } catch (Exception e) {
            log.error("Error during inventory seeding: {}", e.getMessage(), e);
        }
    }

    private void ensureRatePlansExistForHotel(Hotel hotel) {
        log.info("Checking rate plans for hotel: {}", hotel.getName());

        // Create Standard Rate Plan for this hotel
        if (!ratePlanRepository.existsByHotelIdAndCode(hotel.getId(), STANDARD_RATE_CODE)) {
            RatePlan standardRatePlan = new RatePlan();
            standardRatePlan.setHotel(hotel);
            standardRatePlan.setName("Standard Rate");
            standardRatePlan.setCode(STANDARD_RATE_CODE);
            standardRatePlan.setPolicyJson("{\"description\": \"Standard published rate\"}");
            standardRatePlan.setIsActive(true);
            ratePlanRepository.save(standardRatePlan);
            log.info("Created rate plan: {} for hotel: {}", STANDARD_RATE_CODE, hotel.getName());
        }

        // Create Walk-in Rate Plan for this hotel
        if (!ratePlanRepository.existsByHotelIdAndCode(hotel.getId(), WALKIN_RATE_CODE)) {
            RatePlan walkinRatePlan = new RatePlan();
            walkinRatePlan.setHotel(hotel);
            walkinRatePlan.setName("Walk-in Rate");
            walkinRatePlan.setCode(WALKIN_RATE_CODE);
            walkinRatePlan.setPolicyJson("{\"description\": \"Rate for walk-in guests\"}");
            walkinRatePlan.setIsActive(true);
            ratePlanRepository.save(walkinRatePlan);
            log.info("Created rate plan: {} for hotel: {}", WALKIN_RATE_CODE, hotel.getName());
        }

        log.info("Rate plans ready for hotel: {}", hotel.getName());
    }

    private void seedInventoryForHotel(Hotel hotel) {
        log.info("Processing hotel: {} (ID: {})", hotel.getName(), hotel.getId());

        // 1. Ensure rate plans exist for this hotel
        ensureRatePlansExistForHotel(hotel);

        List<RoomType> roomTypes = roomTypeRepository.findByHotelId(hotel.getId());
        if (roomTypes.isEmpty()) {
            log.warn("No room types found for hotel: {}. Skipping.", hotel.getName());
            return;
        }

        RatePlan standardRatePlan = ratePlanRepository.findByHotelIdAndCode(hotel.getId(), STANDARD_RATE_CODE)
                .orElseThrow(() -> new RuntimeException("Standard rate plan not found for hotel: " + hotel.getName()));
        RatePlan walkinRatePlan = ratePlanRepository.findByHotelIdAndCode(hotel.getId(), WALKIN_RATE_CODE)
                .orElseThrow(() -> new RuntimeException("Walk-in rate plan not found for hotel: " + hotel.getName()));

        int totalInventoryCreated = 0;
        int totalRatesCreated = 0;

        for (RoomType roomType : roomTypes) {
            log.info("  - Room Type: {} (ID: {}, Total Rooms: {})", 
                    roomType.getName(), roomType.getId(), roomType.getTotalRooms());

            LocalDate startDate = LocalDate.now();
            LocalDate endDate = startDate.plusDays(DAYS_TO_SEED);

            int inventoryCreated = 0;
            int ratesCreated = 0;

            for (LocalDate date = startDate; date.isBefore(endDate); date = date.plusDays(1)) {
                // Create inventory if not exists
                if (!inventoryRepository.existsByHotelIdAndRoomTypeIdAndDate(
                        hotel.getId(), roomType.getId(), date)) {
                    
                    Inventory inventory = new Inventory();
                    inventory.setHotel(hotel);
                    inventory.setRoomType(roomType);
                    inventory.setDate(date);
                    inventory.setAllotment(roomType.getTotalRooms() != null ? roomType.getTotalRooms() : 10);
                    inventoryRepository.save(inventory);
                    inventoryCreated++;
                }

                // Create rates if not exists
                BigDecimal basePrice = determineBasePrice(roomType);

                // Standard rate
                if (!rateRepository.existsByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(
                        hotel.getId(), roomType.getId(), standardRatePlan.getId(), date)) {
                    
                    Rate standardRate = new Rate();
                    standardRate.setHotel(hotel);
                    standardRate.setRoomType(roomType);
                    standardRate.setRatePlan(standardRatePlan);
                    standardRate.setDate(date);
                    standardRate.setPrice(basePrice);
                    rateRepository.save(standardRate);
                    ratesCreated++;
                }

                // Walk-in rate (10% higher)
                if (!rateRepository.existsByHotelIdAndRoomTypeIdAndRatePlanIdAndDate(
                        hotel.getId(), roomType.getId(), walkinRatePlan.getId(), date)) {
                    
                    Rate walkinRate = new Rate();
                    walkinRate.setHotel(hotel);
                    walkinRate.setRoomType(roomType);
                    walkinRate.setRatePlan(walkinRatePlan);
                    walkinRate.setDate(date);
                    walkinRate.setPrice(basePrice.multiply(BigDecimal.valueOf(1.1)));
                    rateRepository.save(walkinRate);
                    ratesCreated++;
                }
            }

            if (inventoryCreated > 0 || ratesCreated > 0) {
                log.info("    Created {} inventory records and {} rate records", 
                        inventoryCreated, ratesCreated);
            }

            totalInventoryCreated += inventoryCreated;
            totalRatesCreated += ratesCreated;
        }

        log.info("Hotel {} summary: {} inventories, {} rates created", 
                hotel.getName(), totalInventoryCreated, totalRatesCreated);
    }

    private BigDecimal determineBasePrice(RoomType roomType) {
        String name = roomType.getName().toLowerCase();
        
        if (name.contains("suite")) {
            return BigDecimal.valueOf(3000000); // 3M VND
        } else if (name.contains("deluxe")) {
            return BigDecimal.valueOf(2000000); // 2M VND
        } else if (name.contains("superior")) {
            return BigDecimal.valueOf(1500000); // 1.5M VND
        } else if (name.contains("standard")) {
            return BigDecimal.valueOf(1200000); // 1.2M VND
        } else {
            return BigDecimal.valueOf(1500000); // Default 1.5M VND
        }
    }
}
