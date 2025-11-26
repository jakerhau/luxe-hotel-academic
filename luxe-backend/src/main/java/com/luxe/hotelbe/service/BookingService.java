package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.BookingRequest;
import com.luxe.hotelbe.dto.request.CheckinRequest;
import com.luxe.hotelbe.dto.request.CheckoutRequest;
import com.luxe.hotelbe.dto.request.RevokeCardRequest;
import com.luxe.hotelbe.dto.request.MoveRoomRequest;
import com.luxe.hotelbe.dto.response.BookingResponse;
import com.luxe.hotelbe.dto.response.BookingListResponse;
import com.luxe.hotelbe.dto.response.BookingDetailsResponse;

import java.util.List;

public interface BookingService {
    BookingResponse createBooking(BookingRequest request);
    BookingResponse getBookingByCode(String code);
    BookingDetailsResponse getBookingDetailsByCode(String code);
    
    List<BookingResponse> getArrivals(String date);
    List<BookingResponse> getInHouse();
    List<BookingResponse> getDepartures(String date);
    
    BookingResponse checkin(String bookingCode, CheckinRequest request);
    BookingResponse checkout(String bookingCode, CheckoutRequest request);
    
    List<BookingResponse> getAllBookings();
    List<BookingResponse> searchBookings(String keyword);
    
    BookingResponse revokeCard(String bookingCode, RevokeCardRequest request);
    
    BookingResponse moveRoom(String bookingCode, MoveRoomRequest request);
    
    List<BookingListResponse> getBookingsByUserId(Long userId);
    
    // ========================
    // Outlet/Ticket endpoints
    // ========================
    
    /**
     * Get active (CHECKED_IN) booking by room number
     * Used by Outlet module to query booking for cash ticket sales
     */
    BookingResponse getActiveBookingByRoomNumber(String roomNumber);
    
    /**
     * Get active (CHECKED_IN) booking by card code
     * Used by Outlet module to query booking for folio ticket sales
     */
    BookingResponse getActiveBookingByCardCode(String cardCode);
}

