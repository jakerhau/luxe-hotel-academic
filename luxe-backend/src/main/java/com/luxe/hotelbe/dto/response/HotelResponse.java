package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
public class HotelResponse {
    private Long id;
    private String name;
    private String city;
    private String address;
    private String contactPhone;
    private String contactEmail;
    private String timezone;
    private String currency;
    private String hotelDescription;
    private List<String> amenities;
    private String coverImage;
    private List<String> galleryImages;
    private Map<String , Object> taxConfigJson;
    private HotelDetailResponse.PricingRange pricingRange;
    private Integer totalRooms;
}
