package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.HotelRequestDTO;
import com.luxe.hotelbe.dto.response.HotelDetailResponse;
import com.luxe.hotelbe.dto.response.HotelResponse;

import java.util.List;
import java.util.Optional;

public interface HotelService {

    public List<HotelResponse> getAllHotels();

    public Optional<HotelResponse> getHotelById(Long id);
    
    public Optional<HotelDetailResponse> getHotelDetail(Long id);

    public List<HotelResponse> getHotelsByCity(String city);


    public HotelResponse createHotel(HotelRequestDTO request);

    public Optional<HotelResponse> updateHotel(Long id, HotelRequestDTO request);

    public boolean deleteHotel(Long id);
}
