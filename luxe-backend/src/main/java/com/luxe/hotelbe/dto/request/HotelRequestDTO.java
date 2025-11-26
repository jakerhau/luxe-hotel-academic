package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
public class HotelRequestDTO {
    @NotBlank(message = "Hotel name is required")
    private String name;

    @NotBlank(message = "City is required")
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
}
