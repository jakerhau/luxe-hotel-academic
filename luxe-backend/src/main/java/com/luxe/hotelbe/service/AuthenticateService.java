package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.LoginRequest;
import com.luxe.hotelbe.dto.request.RegisterRequest;
import com.luxe.hotelbe.dto.request.RequestToken;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ForgotPasswordRequest;
import com.luxe.hotelbe.dto.response.AuthenticateResponse;

public interface AuthenticateService {
    AuthenticateResponse login (LoginRequest loginRequest);
    AuthenticateResponse staffLogin (LoginRequest loginRequest);
    void logout(RequestToken token);
    AuthenticateResponse register(RegisterRequest request);
    Boolean forgotPassword(ForgotPasswordRequest request);
    Boolean resetPassword(ResetPasswordRequest request);
}
