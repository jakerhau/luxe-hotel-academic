package com.luxe.hotelbe.dto.request;

import lombok.Data;

import java.util.List;

@Data
public class UpdateRoomType {
    private String name;
    private Integer capacity;
    private String description;
    // List of amenities; null means no change
    private List<String> amenities;
    private String coverImage;
    private List<String> galleryImages;
}
