package com.luxe.hotelbe.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@JsonInclude(JsonInclude.Include.NON_NULL)
public class UserAuthResponse {
    Long id;
    Long hotelId;
    String hotelName;
    String roleCode;
    String roleName;
    String citizenId;
    String fullName;
    String email;
    String phone;
    Integer port;
    Boolean isActive;
    LocalDateTime createdAt;
}
