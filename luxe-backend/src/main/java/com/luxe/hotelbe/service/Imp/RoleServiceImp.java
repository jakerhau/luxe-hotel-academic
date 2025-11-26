package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.RoleRequest;
import com.luxe.hotelbe.dto.response.RoleResponse;
import com.luxe.hotelbe.entity.Role;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.RoleMapper;
import com.luxe.hotelbe.repository.RoleRepository;
import com.luxe.hotelbe.service.RoleService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class RoleServiceImp implements RoleService {

    RoleRepository roleRepository;
    RoleMapper roleMapper;


    @Override
    public List<RoleResponse> getAllRoles() {
        return roleRepository.findByIsActiveTrue()
                .stream()
                .map(roleMapper::toRoleResponse)
                .toList();
    }

    @Override
    public RoleResponse createRole(RoleRequest roleRequest) {
        if(roleRepository.existsRoleByName((roleRequest.getName()))) {
            throw new AppException(ErrorCode.ROLE_NAME_EXIST);
        }
        var role = roleMapper.toRole(roleRequest);
        role = roleRepository.save(role);
        return roleMapper.toRoleResponse(role);
    }

    @Override
    public RoleResponse getRoleById(String id) {
        var role = roleRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        return roleMapper.toRoleResponse(role);
    }

    @Override
    public RoleResponse updateRole(String id, RoleRequest roleRequest) {
        Role role = roleRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        roleMapper.updateRoleFromRequest(roleRequest, role);

        Role saved = roleRepository.save(role);
        return roleMapper.toRoleResponse(saved);
    }

    @Override
    public Boolean deleteRole(String id) {
        return roleRepository.findById(id).map(role -> {
            role.setIsActive(false);
            roleRepository.save(role);
            return true;
        }).orElse(false);
    }
}
