package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.response.AvailableRoomTypeResponse;
import com.luxe.hotelbe.dto.response.HotelSearchResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.dto.response.RoomAvailabilityViewResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.mapper.AvailabilityMapper;
import com.luxe.hotelbe.mapper.RoomTypeMapper;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.CustomerService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
public class CustomerServiceImp implements CustomerService {

    RoomTypeRepository roomTypeRepository;
    RateRepository rateRepository;
    InventoryRepository inventoryRepository;
    RestrictionRepository restrictionRepository;
    InventoryLedgerRepository inventoryLedgerRepository;
    HotelRepository hotelRepository;
    AvailabilityMapper availabilityMapper;
    RoomTypeMapper roomTypeMapper;

    @Override
    @Transactional(readOnly = true)
    public List<AvailableRoomTypeResponse> searchAvailableRoomTypes(String checkinDate, String checkoutDate, int adults, int children, Long hotelId) {
        LocalDate checkin = LocalDate.parse(checkinDate);
        LocalDate checkout = LocalDate.parse(checkoutDate);
        
        // Validate dates
        if (checkout.isBefore(checkin) || checkout.isEqual(checkin)) {
            return Collections.emptyList();
        }

        // Single complex query using the view
        List<RoomAvailabilityViewResponse> viewResults = queryRoomAvailabilityView(hotelId, checkin, checkout);
        
        // Group by room type and calculate aggregated results
        Map<Long, List<RoomAvailabilityViewResponse>> groupedByRoomType = viewResults.stream()
                .collect(Collectors.groupingBy(RoomAvailabilityViewResponse::getRoomTypeId));

        List<AvailableRoomTypeResponse> results = new ArrayList<>();
        int nights = (int) ChronoUnit.DAYS.between(checkin, checkout);

        for (Map.Entry<Long, List<RoomAvailabilityViewResponse>> entry : groupedByRoomType.entrySet()) {
            List<RoomAvailabilityViewResponse> roomTypeData = entry.getValue();
            
            // Check capacity using mapper
            if (!availabilityMapper.meetsCapacityRequirement(roomTypeData, adults, children)) {
                continue;
            }

            // Calculate minimum available rooms using mapper
            int minAvailableRooms = availabilityMapper.calculateMinAvailableRooms(roomTypeData);
            if (minAvailableRooms <= 0) {
                continue;
            }

            // Check restrictions using mapper
            if (availabilityMapper.hasRestrictions(roomTypeData)) {
                continue;
            }

            // Check minimum length of stay using mapper
            if (!availabilityMapper.meetsMinLosRequirement(roomTypeData, nights)) {
                continue;
            }

            // Calculate average price using mapper
            BigDecimal averagePrice = availabilityMapper.calculateAveragePrice(roomTypeData);

            // Create response using mapper
            RoomAvailabilityViewResponse firstDay = roomTypeData.get(0);
            AvailableRoomTypeResponse response = availabilityMapper.toAvailableRoomTypeResponse(firstDay);
            
            // Set calculated fields
            response.setAvailableRooms(minAvailableRooms);
            response.setIsAvailable(minAvailableRooms > 0);
            response.setCheckinDate(checkinDate);
            response.setCheckoutDate(checkoutDate);
            response.setNights(nights);
            response.setPrice(averagePrice);
            response.setTotalPrice(averagePrice.multiply(BigDecimal.valueOf(nights)));

            results.add(response);
        }

        return results;
    }

    /**
     * Query the room availability view
     * Một câu SELECT phức tạp trên view v_room_type_availability
     */
    @Transactional(readOnly = true)
    private List<RoomAvailabilityViewResponse> queryRoomAvailabilityView(Long hotelId, LocalDate checkin, LocalDate checkout) {
        // This would be implemented with a native query or @Query annotation
        // For now, we'll simulate the view query with multiple queries
        // In production, this should be a single native query on the view
        
        List<RoomType> roomTypes = roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId);
        if (roomTypes.isEmpty()) {
            return Collections.emptyList();
        }

        List<Long> roomTypeIds = roomTypes.stream()
                .map(RoomType::getId)
                .collect(Collectors.toList());

        // Get inventory data
        List<Inventory> inventories = inventoryRepository.findInventoryInRange(hotelId, roomTypeIds, checkin, checkout.minusDays(1));
        
        // Get ledger data (hold/book deltas)
        List<InventoryLedger> ledgers = inventoryLedgerRepository.findLedgerInRange(hotelId, roomTypeIds, checkin, checkout.minusDays(1));
        
        // Get rates
        List<Rate> rates = rateRepository.findRatesInRange(hotelId, roomTypeIds, 1L, checkin, checkout.minusDays(1));
        
        // Get restrictions
        List<Restriction> restrictions = restrictionRepository.findRestrictionsInRange(hotelId, roomTypeIds, "ALL", checkin, checkout.minusDays(1));

        // Create view-like results
        List<RoomAvailabilityViewResponse> results = new ArrayList<>();
        
        for (Inventory inventory : inventories) {
            // Find corresponding ledger entry
            InventoryLedger ledger = ledgers.stream()
                    .filter(l -> l.getHotel().getId().equals(inventory.getHotel().getId()) &&
                               l.getRoomType().getId().equals(inventory.getRoomType().getId()) &&
                               l.getDate().equals(inventory.getDate()))
                    .findFirst()
                    .orElse(null);

            // Find corresponding rate
            Rate rate = rates.stream()
                    .filter(r -> r.getHotel().getId().equals(inventory.getHotel().getId()) &&
                               r.getRoomType().getId().equals(inventory.getRoomType().getId()) &&
                               r.getDate().equals(inventory.getDate()))
                    .findFirst()
                    .orElse(null);

            // Find corresponding restriction
            Restriction restriction = restrictions.stream()
                    .filter(res -> res.getHotel().getId().equals(inventory.getHotel().getId()) &&
                                 res.getRoomType().getId().equals(inventory.getRoomType().getId()) &&
                                 res.getDate().equals(inventory.getDate()))
                    .findFirst()
                    .orElse(null);

            int holdDelta = ledger != null ? ledger.getHoldDelta() : 0;
            int bookDelta = ledger != null ? ledger.getBookDelta() : 0;
            int availableRooms = inventory.getAllotment() - holdDelta - bookDelta;

            RoomAvailabilityViewResponse viewResult = RoomAvailabilityViewResponse.builder()
                    .hotelId(inventory.getHotel().getId())
                    .roomTypeId(inventory.getRoomType().getId())
                    .roomTypeName(inventory.getRoomType().getName())
                    .capacity(inventory.getRoomType().getCapacity())
                    .amenities(inventory.getRoomType().getAmenities())
                    .description(inventory.getRoomType().getDescription())
                    .coverImage(inventory.getRoomType().getCoverImage())
                    .galleryImages(inventory.getRoomType().getGalleryImages())
                    .totalInventory(inventory.getAllotment())
                    .holdDelta(holdDelta)
                    .bookDelta(bookDelta)
                    .availableRooms(availableRooms)
                    .price(rate != null ? rate.getPrice() : BigDecimal.ZERO)
                    .ratePlanId(rate != null ? rate.getRatePlan().getId() : null)
                    .ratePlanName(rate != null ? rate.getRatePlan().getName() : null)
                    .ratePlanCode(rate != null ? rate.getRatePlan().getCode() : null)
                    .minLos(restriction != null ? restriction.getMinLos() : null)
                    .maxLos(restriction != null ? restriction.getMaxLos() : null)
                    .cta(restriction != null ? restriction.getCta() : null)
                    .ctd(restriction != null ? restriction.getCtd() : null)
                    .stopSellDirect(restriction != null ? restriction.getStopSellDirect() : null)
                    .stopSellOta(restriction != null ? restriction.getStopSellOta() : null)
                    .build();

            results.add(viewResult);
        }

        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomTypeResponse> getRoomTypesByHotel(Long hotelId) {
        return roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId).stream()
                .map(roomTypeMapper::toRoomTypeResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public RoomTypeResponse getRoomTypeDetails(Long hotelId, Long roomTypeId) {
        return roomTypeRepository.findByHotelIdAndIsActiveTrue(hotelId).stream()
                .filter(rt -> rt.getId().equals(roomTypeId))
                .findFirst()
                .map(roomTypeMapper::toRoomTypeResponse)
                .orElse(null);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AvailableRoomTypeResponse> getRoomRates(Long hotelId, Long roomTypeId, String checkinDate, String checkoutDate, int adults, int children) {
        // Filter the general search to only this room type
        List<AvailableRoomTypeResponse> allResults = searchAvailableRoomTypes(checkinDate, checkoutDate, adults, children, hotelId);
        return allResults.stream()
                .filter(result -> result.getRoomTypeId().equals(roomTypeId))
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<AvailableRoomTypeResponse> searchRoomsWithFilters(Long hotelId, String checkinDate, String checkoutDate, int adults, int children, Double minPrice, Double maxPrice, List<String> amenities, String sortBy) {
        List<AvailableRoomTypeResponse> results = searchAvailableRoomTypes(checkinDate, checkoutDate, adults, children, hotelId);

        // Apply price filters
        if (minPrice != null) {
            results = results.stream()
                    .filter(room -> room.getPrice().doubleValue() >= minPrice)
                    .collect(Collectors.toList());
        }
        if (maxPrice != null) {
            results = results.stream()
                    .filter(room -> room.getPrice().doubleValue() <= maxPrice)
                    .collect(Collectors.toList());
        }

        // Apply amenities filter
        if (amenities != null && !amenities.isEmpty()) {
            results = results.stream()
                    .filter(room -> room.getAmenities() != null && 
                            new HashSet<>(room.getAmenities()).containsAll(amenities))
                    .collect(Collectors.toList());
        }

        // Apply sorting
        switch (sortBy.toLowerCase()) {
            case "price":
                results.sort(Comparator.comparing(AvailableRoomTypeResponse::getPrice));
                break;
            case "price-desc":
                results.sort(Comparator.comparing(AvailableRoomTypeResponse::getPrice).reversed());
                break;
            case "name":
                results.sort(Comparator.comparing(AvailableRoomTypeResponse::getRoomTypeName));
                break;
            case "capacity":
                results.sort(Comparator.comparing(AvailableRoomTypeResponse::getCapacity).reversed());
                break;
        }

        return results;
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomTypeResponse> getRecommendedRoomTypes() {
        // Get first 3 active room types across all hotels
        return roomTypeRepository.findByIsActiveTrue().stream()
                .limit(3)
                .map(roomTypeMapper::toRoomTypeResponse)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<HotelSearchResponse> searchHotels(String city, String checkin, String checkout, int adults, Integer children) {
        // Parse dates
        LocalDate checkinDate = LocalDate.parse(checkin);
        LocalDate checkoutDate = LocalDate.parse(checkout);
        
        // Validate dates
        if (checkoutDate.isBefore(checkinDate) || checkoutDate.isEqual(checkinDate)) {
            return Collections.emptyList();
        }
        
        // Get all active hotels filtered by city if provided
        List<Hotel> hotels = hotelRepository.findByIsActiveTrue().stream()
                .filter(hotel -> city == null || city.isBlank() || hotel.getCity().equalsIgnoreCase(city))
                .collect(Collectors.toList());
        
        List<HotelSearchResponse> results = new ArrayList<>();
        
        // For each hotel, find available rooms
        for (Hotel hotel : hotels) {
            // Get available rooms for this hotel
            List<AvailableRoomTypeResponse> availableRooms = searchAvailableRoomTypes(
                    checkin, checkout, adults, children != null ? children : 0, hotel.getId());
            
            // Only add hotel if it has available rooms
            if (!availableRooms.isEmpty()) {
                HotelSearchResponse hotelResponse = HotelSearchResponse.builder()
                        .hotelId(hotel.getId())
                        .hotelName(hotel.getName())
                        .city(hotel.getCity())
                        .coverImage(hotel.getCoverImage())
                        .amenities(hotel.getAmenities() != null ? hotel.getAmenities() : new ArrayList<>())
                        .build();
                
                // Map available rooms to RoomInfo
                List<HotelSearchResponse.RoomInfo> roomInfos = availableRooms.stream()
                        .map(room -> {
                            String coverImage = null;
                            if (room.getImageUrls() != null && !room.getImageUrls().isEmpty()) {
                                coverImage = room.getImageUrls().get(0);
                            }
                            return HotelSearchResponse.RoomInfo.builder()
                                    .roomTypeId(room.getRoomTypeId())
                                    .name(room.getRoomTypeName())
                                    .capacity(room.getCapacity())
                                    .pricePerNight(room.getPrice())
                                    .currency(room.getCurrency())
                                    .availableRooms(room.getAvailableRooms())
                                    .coverImage(coverImage)
                                    .build();
                        })
                        .collect(Collectors.toList());
                
                hotelResponse.setRooms(roomInfos);
                results.add(hotelResponse);
            }
        }
        
        return results;
    }
}
