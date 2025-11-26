package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.LoginRequest;
import com.luxe.hotelbe.dto.request.RegisterRequest;
import com.luxe.hotelbe.dto.request.RequestToken;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ForgotPasswordRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.AuthenticateResponse;
import com.luxe.hotelbe.service.AuthenticateService;
import com.luxe.hotelbe.service.JwtService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
@Slf4j
public class AuthController {
    AuthenticateService authenticateService;
    JwtService jwtService;

    @RequestMapping(method = RequestMethod.POST, value = "/register")
    public ApiResponse<AuthenticateResponse> register(@Valid @RequestBody RegisterRequest registerRequest) {
        log.info("Register: {}", registerRequest.getEmail());
        return ApiResponse.<AuthenticateResponse>builder()
                .result(authenticateService.register(registerRequest))
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/login")
    public ApiResponse<AuthenticateResponse> login (@RequestBody LoginRequest loginRequest) {
        log.info("Login{}", loginRequest);
        return ApiResponse.<AuthenticateResponse>builder()
                .result(authenticateService.login(loginRequest))
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/staff/login")
    public ApiResponse<AuthenticateResponse> staffLogin (@RequestBody LoginRequest loginRequest) {
        log.info("Staff Login{}", loginRequest);
        return ApiResponse.<AuthenticateResponse>builder()
                .result(authenticateService.staffLogin(loginRequest))
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/logout")
    public ApiResponse<Boolean> logout (@RequestBody RequestToken request) {
        authenticateService.logout(request);
        return ApiResponse.<Boolean>builder()
                .result(true)
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/verify")
    public ApiResponse<Boolean> verifyToken (@RequestBody RequestToken request) {
        return ApiResponse.<Boolean>builder()
                .result(jwtService.verifyToken(request))
                .build();
    }


    @RequestMapping(method = RequestMethod.POST, value = "/refresh-token")
    public ApiResponse<AuthenticateResponse> refreshToken (@RequestBody RequestToken request) {
        return ApiResponse.<AuthenticateResponse>builder()
                .result(jwtService.refreshToken(request))
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/reset-password")
    public ApiResponse<Boolean> resetPassword (@Valid @RequestBody ResetPasswordRequest request) {
        log.info("Reset password for email: {}", request.getEmail());
        return ApiResponse.<Boolean>builder()
                .result(authenticateService.resetPassword(request))
                .build();
    }

    @RequestMapping(method = RequestMethod.POST, value = "/forgot-password")
    public ApiResponse<Boolean> forgotPassword (@Valid @RequestBody ForgotPasswordRequest request) {
        log.info("Forgot password request for email: {}", request.getEmail());
        return ApiResponse.<Boolean>builder()
                .result(authenticateService.forgotPassword(request))
                .build();
    }

}
