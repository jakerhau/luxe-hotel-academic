package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CreateUserRequest {
    @NotNull
    String fullName;
    @Email
    String email;
    @NotNull
    String password;
    @NotNull
    Long hotelId;
    @NotNull
    String roleName;
    @NotNull
    String citizenId;
    @NotNull
    String phone;
    // Optional: Only for staff accounts; must be >= 10001 when provided
    @Min(10001)
    Integer port;
}
