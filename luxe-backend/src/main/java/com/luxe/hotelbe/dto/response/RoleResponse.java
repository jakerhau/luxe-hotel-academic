package com.luxe.hotelbe.dto.response;

import lombok.Data;

import java.time.LocalDateTime;

@Data
public class RoleResponse {
    private String code;
    private String name;
    private String description;
    private LocalDateTime createdAt;
}
