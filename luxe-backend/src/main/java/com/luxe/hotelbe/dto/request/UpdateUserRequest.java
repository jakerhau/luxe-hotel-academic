package com.luxe.hotelbe.dto.request;

import lombok.Data;

@Data
public class UpdateUserRequest {
    private String fullName;
    private String phone;
    private Long hotelId;
    private String roleName;
    private Integer port; // Optional: for staff only, >= 10001, unique
}


