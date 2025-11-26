package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.HoldRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.AvailableRoomTypeResponse;
import com.luxe.hotelbe.dto.response.HoldResponse;
import com.luxe.hotelbe.dto.response.HotelSearchResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;
import com.luxe.hotelbe.service.CustomerService;
import com.luxe.hotelbe.service.HoldService;
import jakarta.validation.Valid;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import lombok.RequiredArgsConstructor;

import java.util.Arrays;
import java.util.List;

@RestController
@RequestMapping("/api/public")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class CustomerController {

    CustomerService customerService;
    HoldService holdService;

    /**
     * Global hotel search
     * Tìm kiếm khách sạn toàn cục theo city, dates và guests
     */
    @GetMapping("/search")
    public ApiResponse<List<HotelSearchResponse>> searchHotels(
            @RequestParam(required = false) String city,
            @RequestParam("checkin") String checkin,
            @RequestParam("checkout") String checkout,
            @RequestParam("adults") int adults,
            @RequestParam(required = false, defaultValue = "0") Integer children
    ) {
        return ApiResponse.<List<HotelSearchResponse>>builder()
                .result(customerService.searchHotels(city, checkin, checkout, adults, children))
                .message("Hotels search completed successfully")
                .status(200)
                .build();
    }

    /**
     * Get recommended room types
     * Lấy danh sách 3 loại phòng nổi bật
     */
    @GetMapping("/rooms/recommend")
    public ApiResponse<List<RoomTypeResponse>> getRecommendedRoomTypes() {
        return ApiResponse.<List<RoomTypeResponse>>builder()
                .result(customerService.getRecommendedRoomTypes())
                .message("Recommended room types retrieved successfully")
                .status(200)
                .build();
    }

    /**
     * Search available room types for specific dates
     * Tìm kiếm loại phòng có sẵn cho ngày cụ thể
     */
    @GetMapping("/hotels/{hotelId}/availability")
    public ApiResponse<List<AvailableRoomTypeResponse>> searchAvailability(
            @RequestParam("checkin_date") String checkinDate,
            @RequestParam("checkout_date") String checkoutDate,
            @RequestParam("adults") int adults,
            @RequestParam("children") int children,
            @RequestParam("hotel_id") Long hotelId
    ) {
        return ApiResponse.<List<AvailableRoomTypeResponse>>builder()
                .result(customerService.searchAvailableRoomTypes(checkinDate, checkoutDate, adults, children, hotelId))
                .message("Availability search completed successfully")
                .status(200)
                .build();
    }

    /**
     * Get all room types for a hotel
     * Lấy tất cả loại phòng của khách sạn
     */
    @GetMapping("/hotels/{hotelId}/room-types")
    public ApiResponse<List<RoomTypeResponse>> getRoomTypes(
            @PathVariable Long hotelId
    ) {
        return ApiResponse.<List<RoomTypeResponse>>builder()
                .result(customerService.getRoomTypesByHotel(hotelId))
                .message("Room types retrieved successfully")
                .status(200)
                .build();
    }

    /**
     * Get room type details by ID
     * Lấy chi tiết loại phòng theo ID
     */
    @GetMapping("/hotels/{hotelId}/room-types/{roomTypeId}")
    public ApiResponse<RoomTypeResponse> getRoomTypeDetails(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId
    ) {
        return ApiResponse.<RoomTypeResponse>builder()
                .result(customerService.getRoomTypeDetails(hotelId, roomTypeId))
                .message("Room type details retrieved successfully")
                .status(200)
                .build();
    }

    /**
     * Get room rates for specific room type and date range
     * Lấy giá phòng cho loại phòng cụ thể và khoảng thời gian
     */
    @GetMapping("/hotels/{hotelId}/room-types/{roomTypeId}/rates")
    public ApiResponse<List<AvailableRoomTypeResponse>> getRoomRates(
            @PathVariable Long hotelId,
            @PathVariable Long roomTypeId,
            @RequestParam("checkin_date") String checkinDate,
            @RequestParam("checkout_date") String checkoutDate,
            @RequestParam(value = "adults", defaultValue = "2") int adults,
            @RequestParam(value = "children", defaultValue = "0") int children
    ) {
        return ApiResponse.<List<AvailableRoomTypeResponse>>builder()
                .result(customerService.getRoomRates(hotelId, roomTypeId, checkinDate, checkoutDate, adults, children))
                .message("Room rates retrieved successfully")
                .status(200)
                .build();
    }

    /**
     * Search rooms with filters
     * Tìm kiếm phòng với bộ lọc
     */
    @GetMapping("/hotels/{hotelId}/search")
    public ApiResponse<List<AvailableRoomTypeResponse>> searchRoomsWithFilters(
            @PathVariable Long hotelId,
            @RequestParam("checkin_date") String checkinDate,
            @RequestParam("checkout_date") String checkoutDate,
            @RequestParam(value = "adults", defaultValue = "2") int adults,
            @RequestParam(value = "children", defaultValue = "0") int children,
            @RequestParam(value = "min_price", required = false) Double minPrice,
            @RequestParam(value = "max_price", required = false) Double maxPrice,
            @RequestParam(value = "amenities", required = false) String amenitiesParam,
            @RequestParam(value = "sort_by", defaultValue = "price") String sortBy
    ) {
        // Parse amenities from comma-separated string
        List<String> amenities = null;
        if (amenitiesParam != null && !amenitiesParam.trim().isEmpty()) {
            amenities = Arrays.asList(amenitiesParam.split(","));
            // Trim whitespace from each amenity
            amenities = amenities.stream()
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .collect(java.util.stream.Collectors.toList());
        }
        
        return ApiResponse.<List<AvailableRoomTypeResponse>>builder()
                .result(customerService.searchRoomsWithFilters(hotelId, checkinDate, checkoutDate, adults, children, minPrice, maxPrice, amenities, sortBy))
                .message("Room search completed successfully")
                .status(200)
                .build();
    }

    /**
     * Hold room
     * Giữ phòng
     */
    @PostMapping("/hotels/{hotelId}/hold")
    public ApiResponse<HoldResponse> holdRoom(
            @PathVariable Long hotelId,
            @Valid @RequestBody HoldRequest request
    ) {
        HoldResponse holdResponse = holdService.holdRoom(hotelId, request);
        return ApiResponse.<HoldResponse>builder()
                .result(holdResponse)
                .message("Room held successfully")
                .status(200)
                .build();
    }

    /**
     * Get hold by token
     * Lấy thông tin hold theo token
     */
    @GetMapping("/hotels/{hotelId}/hold/{token}")
    public ApiResponse<HoldResponse> getHoldByToken(@PathVariable String token) {
        HoldResponse holdResponse = holdService.getHoldByToken(token);
        return ApiResponse.<HoldResponse>builder()
                .result(holdResponse)
                .message("Hold retrieved successfully")
                .status(200)
                .build();
    }

    /**
     * Release hold
     * Hủy hold
     */
    @DeleteMapping("/hotels/{hotelId}/hold/{token}")
    public ApiResponse<Void> releaseHold(@PathVariable String token) {
        holdService.releaseHold(token);
        return ApiResponse.<Void>builder()
                .message("Hold released successfully")
                .status(200)
                .build();
    }

    
}
