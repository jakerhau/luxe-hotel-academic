package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class ResetPasswordRequest {
    @NotNull(message = "Email is required")
    @Email(message = "Email must be valid")
    private String email;
    
    @NotNull(message = "New password is required")
    @Size(min = 6, message = "Password must be at least 6 characters")
    private String newPassword;
    
    // For demo purposes - hardcoded to "123456"
    // In real app this would be sent via email and stored in Redis/DB
    @NotNull(message = "Verification code is required")
    private String verificationCode;
}



