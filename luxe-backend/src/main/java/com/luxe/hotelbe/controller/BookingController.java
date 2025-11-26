package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.BookingRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.BookingResponse;
import com.luxe.hotelbe.dto.response.BookingListResponse;
import com.luxe.hotelbe.dto.response.BookingDetailsResponse;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.service.BookingService;
import com.luxe.hotelbe.service.BookingRoomService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/public/bookings")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class BookingController {

    BookingService bookingService;
    BookingRoomService bookingRoomService;

    @PostMapping
    public ApiResponse<BookingResponse> createBooking(@RequestBody BookingRequest request) {
        BookingResponse booking = bookingService.createBooking(request);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Booking created")
                .result(booking)
                .build();
    }

    @GetMapping("/{bookingCode}")
    public ApiResponse<BookingResponse> getBookingByCode(@PathVariable String bookingCode) {
        BookingResponse booking = bookingService.getBookingByCode(bookingCode);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Booking found")
                .result(booking)
                .build();
    }

    /**
     * Get detailed booking information including guests, folio lines, and room details
     */
    @GetMapping("/{bookingCode}/details")
    public ApiResponse<BookingDetailsResponse> getBookingDetails(@PathVariable String bookingCode) {
        BookingDetailsResponse details = bookingService.getBookingDetailsByCode(bookingCode);
        return ApiResponse.<BookingDetailsResponse>builder()
                .status(200)
                .message("Booking details retrieved successfully")
                .result(details)
                .build();
    }

    /**
     * API này cho phép khách hàng xem các vé dịch vụ/mã QR mà họ có
     */
    @GetMapping("/{bookingCode}/tickets")
    public void getBookingTickets() {
        // TODO: Implement get booking tickets
    }

    /**
     * Get all bookings for a specific user
     */
    @GetMapping("/user/{userId}")
    public ApiResponse<List<BookingListResponse>> getBookingsByUserId(@PathVariable Long userId) {
        List<BookingListResponse> bookings = bookingService.getBookingsByUserId(userId);
        return ApiResponse.<List<BookingListResponse>>builder()
                .status(200)
                .message("Bookings retrieved successfully")
                .result(bookings)
                .build();
    }

    /**
     * Get rooms assigned to a booking (for PMS operations like checkout verification)
     * This is accessible from public API but intended for internal/PMS use
     */
    @GetMapping("/{bookingId}/rooms")
    public ApiResponse<List<RoomResponse>> getBookingRooms(@PathVariable Long bookingId) {
        List<RoomResponse> rooms = bookingRoomService.getBookingRoomResponses(bookingId);
        return ApiResponse.<List<RoomResponse>>builder()
                .status(200)
                .message("Booking rooms retrieved successfully")
                .result(rooms)
                .build();
    }

    // ========================
    // Outlet/Ticket endpoints
    // ========================

    /**
     * Get active (CHECKED_IN) booking by room number
     * Used by Outlet module to query booking for cash ticket sales
     * Query: GET /api/public/bookings/by-room/{roomNumber}
     */
    @GetMapping("/by-room/{roomNumber}")
    public ApiResponse<BookingResponse> getActiveBookingByRoomNumber(@PathVariable String roomNumber) {
        BookingResponse booking = bookingService.getActiveBookingByRoomNumber(roomNumber);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Active booking found")
                .result(booking)
                .build();
    }

    /**
     * Get active (CHECKED_IN) booking by card code
     * Used by Outlet module to query booking for folio ticket sales
     * Query: GET /api/public/bookings/by-card/{cardCode}
     * 
     * Note: Currently card-booking relationship is not directly mapped in schema
     * This endpoint will return 404 until schema is updated
     */
    @GetMapping("/by-card/{cardCode}")
    public ApiResponse<BookingResponse> getActiveBookingByCardCode(@PathVariable String cardCode) {
        BookingResponse booking = bookingService.getActiveBookingByCardCode(cardCode);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Active booking found")
                .result(booking)
                .build();
    }
}

