package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.RoleRequest;
import com.luxe.hotelbe.dto.response.RoleResponse;

import java.util.List;

public interface RoleService {
    //crud role
    List<RoleResponse> getAllRoles();
    RoleResponse createRole(RoleRequest roleRequest);
    RoleResponse getRoleById(String id);
    RoleResponse updateRole(String id, RoleRequest roleRequest);
    Boolean deleteRole(String id);

}
