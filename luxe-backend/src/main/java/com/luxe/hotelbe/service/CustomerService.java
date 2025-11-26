package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.response.AvailableRoomTypeResponse;
import com.luxe.hotelbe.dto.response.HotelSearchResponse;
import com.luxe.hotelbe.dto.response.RoomTypeResponse;

import java.util.List;

public interface CustomerService {
    List<AvailableRoomTypeResponse> searchAvailableRoomTypes(String checkinDate, String checkoutDate, int adults, int children, Long hotelId);
    List<RoomTypeResponse> getRoomTypesByHotel(Long hotelId);
    RoomTypeResponse getRoomTypeDetails(Long hotelId, Long roomTypeId);
    List<AvailableRoomTypeResponse> getRoomRates(Long hotelId, Long roomTypeId, String checkinDate, String checkoutDate, int adults, int children);
    List<AvailableRoomTypeResponse> searchRoomsWithFilters(Long hotelId, String checkinDate, String checkoutDate, int adults, int children, Double minPrice, Double maxPrice, List<String> amenities, String sortBy);
    List<RoomTypeResponse> getRecommendedRoomTypes();
    List<HotelSearchResponse> searchHotels(String city, String checkin, String checkout, int adults, Integer children);
}
