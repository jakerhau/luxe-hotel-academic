package com.luxe.hotelbe.dto.request;

import lombok.Data;

import java.util.List;

@Data
public class CreateRoomType {
    private String name;
    private String description;
    private Double price;
    private Integer maxOccupancy;
    private List<String> amenities;
    private String coverImage;
    private List<String> galleryImages;
}
