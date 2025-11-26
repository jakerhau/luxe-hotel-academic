package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.CreateUserRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.UserAuthResponse;
import com.luxe.hotelbe.dto.request.UpdateUserRequest;
import com.luxe.hotelbe.service.UserService;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ChangePasswordRequest;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class UserController {
    UserService userService;

    @GetMapping
    public ApiResponse<List<UserAuthResponse>> getAllUsers() {
        return ApiResponse.<List<UserAuthResponse>>builder()
                .message("Fetched all users")
                .result(userService.findAllUserResponses())
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<UserAuthResponse> getUserById(@PathVariable Long id) {
        return ApiResponse.<UserAuthResponse>builder()
                .message("Fetched user by ID")
                .result(userService.findUserResponseById(id))
                .build();
    }

    @PostMapping
    public ApiResponse<UserAuthResponse> createUser(@RequestBody CreateUserRequest request) {
        return ApiResponse.<UserAuthResponse>builder()
                .message("Created user")
                .result(userService.create(request))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<UserAuthResponse> updateUser(@PathVariable Long id, @RequestBody UpdateUserRequest request) {
        return ApiResponse.<UserAuthResponse>builder()
                .message("Updated user")
                .result(userService.update(id, request))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteUser(@PathVariable Long id) {
        userService.delete(id);
        return ApiResponse.<Void>builder()
                .message("Deleted user")
                .build();
    }

    @PostMapping("/{id}/password/reset")
    public ApiResponse<Void> resetPassword(@PathVariable Long id, @RequestBody ResetPasswordRequest request) {
        userService.resetPassword(id, request);
        return ApiResponse.<Void>builder()
                .message("Password reset successfully")
                .build();
    }

    @PostMapping("/{id}/password/change")
    public ApiResponse<Void> changePassword(@PathVariable Long id, @RequestBody ChangePasswordRequest request) {
        userService.changePassword(id, request);
        return ApiResponse.<Void>builder()
                .message("Password changed successfully")
                .build();
    }
}

