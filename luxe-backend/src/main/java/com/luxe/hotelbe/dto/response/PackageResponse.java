package com.luxe.hotelbe.dto.response;

import lombok.Data;

@Data
public class PackageResponse {
    private Long id;
    private String code;
    private String name;
    private String description;
    private String pricingModel;
}

