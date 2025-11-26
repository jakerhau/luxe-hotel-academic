package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CheckinRequest;
import com.luxe.hotelbe.dto.request.CheckoutRequest;
import com.luxe.hotelbe.dto.request.RevokeCardRequest;
import com.luxe.hotelbe.dto.request.MoveRoomRequest;
import com.luxe.hotelbe.dto.request.AddFolioChargeRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.BookingResponse;
import com.luxe.hotelbe.dto.response.RoomResponse;
import com.luxe.hotelbe.service.BookingService;
import com.luxe.hotelbe.service.FolioService;
import com.luxe.hotelbe.service.RoomService;
import com.luxe.hotelbe.entity.FolioLine;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

/**
 * FrontDeskController - Controller for front desk/reception operations
 * 
 * This controller handles:
 * - Viewing arrivals, in-house guests, and departures
 * - Searching bookings
 * - Check-in/Check-out operations
 * - Key card management
 * - Folio management (adding charges)
 * - Room move operations
 */
@RestController
@RequestMapping("/api/pms/front-desk")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class FrontDeskController {

    BookingService bookingService;
    FolioService folioService;
    RoomService roomService;

    /**
     * Get available rooms for check-in based on room type and date
     */
    @GetMapping("/available-rooms")
    public ApiResponse<List<RoomResponse>> getAvailableRooms(
            @RequestParam Long roomTypeId,
            @RequestParam String date
    ) {
        LocalDate checkInDate = LocalDate.parse(date);
        List<RoomResponse> rooms = roomService.getAvailableRoomsForCheckIn(roomTypeId, checkInDate);
        return ApiResponse.<List<RoomResponse>>builder()
                .status(200)
                .message("Fetched available rooms for check-in")
                .result(rooms)
                .build();
    }

    /**
     * Quản lý Bookings: Xem danh sách các booking sắp đến (Arrivals)
     * Supports optional date parameter
     */
    @GetMapping("/arrivals")
    public ApiResponse<List<BookingResponse>> getArrivalsToday(
            @RequestParam(required = false) String date
    ) {
        List<BookingResponse> arrivals = bookingService.getArrivals(date);
        return ApiResponse.<List<BookingResponse>>builder()
                .status(200)
                .message("Fetched arrivals for " + (date != null ? date : "today"))
                .result(arrivals)
                .build();
    }

    /**
     * Quản lý Bookings: Xem danh sách đang ở (In-house)
     */
    @GetMapping("/in-house")
    public ApiResponse<List<BookingResponse>> getInHouse() {
        List<BookingResponse> inHouse = bookingService.getInHouse();
        return ApiResponse.<List<BookingResponse>>builder()
                .status(200)
                .message("Fetched in-house guests")
                .result(inHouse)
                .build();
    }

    /**
     * Quản lý Bookings: Xem danh sách sắp đi (Departures)
     * Supports optional date parameter
     */
    @GetMapping("/departures")
    public ApiResponse<List<BookingResponse>> getDeparturesToday(
            @RequestParam(required = false) String date
    ) {
        List<BookingResponse> departures = bookingService.getDepartures(date);
        return ApiResponse.<List<BookingResponse>>builder()
                .status(200)
                .message("Fetched departures for " + (date != null ? date : "today"))
                .result(departures)
                .build();
    }

    /**
     * Tìm kiếm Booking: Tra cứu một booking cụ thể theo mã, tên khách, hoặc SĐT
     * Nếu keyword rỗng hoặc null, trả về tất cả bookings
     */
    @GetMapping("/search")
    public ApiResponse<List<BookingResponse>> searchBookings(
            @RequestParam(required = false) String keyword) {
        List<BookingResponse> bookings;
        if (keyword == null || keyword.trim().isEmpty()) {
            // Nếu không có keyword, trả về tất cả bookings
            bookings = bookingService.getAllBookings();
        } else {
            bookings = bookingService.searchBookings(keyword);
        }
        return ApiResponse.<List<BookingResponse>>builder()
                .status(200)
                .message("Search results found")
                .result(bookings)
                .build();
    }

    /**
     * Check-in: Gán phòng cụ thể cho khách khi họ đến
     * Quản lý Thẻ từ: Gán/kích hoạt thẻ từ vật lý cho khách khi check-in
     */
    @PostMapping("/check-in/{bookingCode}")
    public ApiResponse<BookingResponse> checkin(
            @PathVariable String bookingCode,
            @RequestBody CheckinRequest request) {
        System.out.println("=== CHECK-IN DEBUG ===");
        System.out.println("Received bookingCode: [" + bookingCode + "]");
        System.out.println("Request: " + request);
        BookingResponse booking = bookingService.checkin(bookingCode, request);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Check-in successful")
                .result(booking)
                .build();
    }

    /**
     * Check-out: Hoàn tất thủ tục, chốt hóa đơn (folio) và thanh toán cho khách khi họ rời đi
     * Quản lý Thẻ từ: Vô hiệu hóa thẻ khi khách trả phòng
     */
    @PostMapping("/check-out/{bookingCode}")
    public ApiResponse<BookingResponse> checkout(
            @PathVariable String bookingCode,
            @RequestBody(required = false) CheckoutRequest request) {
        if (request == null) {
            request = CheckoutRequest.builder().build();
        }
        BookingResponse booking = bookingService.checkout(bookingCode, request);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Check-out successful")
                .result(booking)
                .build();
    }

    /**
     * Quản lý Thẻ từ: Vô hiệu hóa thẻ khi báo mất
     */
    @PatchMapping("/revoke-card/{bookingCode}")
    public ApiResponse<BookingResponse> revokeCard(
            @PathVariable String bookingCode,
            @RequestBody RevokeCardRequest request) {
        BookingResponse booking = bookingService.revokeCard(bookingCode, request);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Card revoked successfully")
                .result(booking)
                .build();
    }

    /**
     * Quản lý Hóa đơn: Ghi nhận các chi phí phát sinh (ví dụ: minibar, dịch vụ phòng) vào folio
     */
    @PostMapping("/folio/{bookingCode}/charges")
    public ApiResponse<FolioLine> addFolioCharge(
            @PathVariable String bookingCode,
            @RequestBody AddFolioChargeRequest request) {
        // Get booking to get bookingId
        BookingResponse booking = bookingService.getBookingByCode(bookingCode);
        
        FolioLine folioLine = folioService.addChargeToFolio(
                booking.getId(),
                request.getDescription(),
                request.getAmount(),
                request.getQty()
        );
        
        return ApiResponse.<FolioLine>builder()
                .status(200)
                .message("Charge added to folio successfully")
                .result(folioLine)
                .build();
    }

    /**
     * Thực hiện Chuyển phòng: Chuyển khách từ phòng này sang phòng khác nếu có sự cố hoặc yêu cầu
     */
    @PatchMapping("/move-room/{bookingCode}")
    public ApiResponse<BookingResponse> moveRoom(
            @PathVariable String bookingCode,
            @RequestBody MoveRoomRequest request) {
        BookingResponse booking = bookingService.moveRoom(bookingCode, request);
        return ApiResponse.<BookingResponse>builder()
                .status(200)
                .message("Room moved successfully")
                .result(booking)
                .build();
    }
}

