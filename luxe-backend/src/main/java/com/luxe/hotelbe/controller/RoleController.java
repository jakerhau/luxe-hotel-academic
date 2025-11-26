package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.RoleRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RoleResponse;
import com.luxe.hotelbe.service.RoleService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/roles")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class RoleController {
    RoleService roleService;

    @GetMapping
    public ApiResponse<List<RoleResponse>> getAllRoles() {
        return ApiResponse.<List<RoleResponse>>builder()
                .message("Fetched all roles")
                .result(roleService.getAllRoles())
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<RoleResponse> getRoleById(@PathVariable String id) {
        return ApiResponse.<RoleResponse>builder()
                .message("Fetched role by ID")
                .result(roleService.getRoleById(id))
                .build();
    }

    @PostMapping
    public ApiResponse<RoleResponse> createRole(@RequestBody RoleRequest roleRequest) {
        return ApiResponse.<RoleResponse>builder()
                .message("Created role")
                .result(roleService.createRole(roleRequest))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<RoleResponse> updateRole(@PathVariable String id, @RequestBody RoleRequest roleRequest) {
        return ApiResponse.<RoleResponse>builder()
                .message("Updated role")
                .result(roleService.updateRole(id, roleRequest))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteRole(@PathVariable String id) {
        boolean deleted = roleService.deleteRole(id);
        if(deleted) {
            return ApiResponse.<Void>builder()
                    .message("Deleted role")
                    .build();
        } else {
            return ApiResponse.<Void>builder()
                    .status(404)
                    .message("Role not found")
                    .build();
        }

    }
}
