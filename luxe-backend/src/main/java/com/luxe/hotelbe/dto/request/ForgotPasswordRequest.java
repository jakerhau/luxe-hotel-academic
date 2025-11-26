package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Email;
import lombok.*;
import lombok.experimental.FieldDefaults;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ForgotPasswordRequest {
    @NotNull(message = "Email is required")
    @Email(message = "Email must be valid")
    String email;
    String otp;
    String newPassword;
}
