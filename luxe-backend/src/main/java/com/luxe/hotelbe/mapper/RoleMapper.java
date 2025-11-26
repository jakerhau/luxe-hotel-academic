package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.RoleRequest;
import com.luxe.hotelbe.dto.response.RoleResponse;
import com.luxe.hotelbe.entity.Role;
import org.mapstruct.*;

@Mapper(componentModel = "spring")
public interface RoleMapper {
    public RoleResponse toRoleResponse(Role role);

    @Mapping(target = "code", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    Role toRole(RoleRequest request);

    @Mapping(target = "createdAt", ignore = true)
    Role toRoleFromResponse(RoleResponse response);

    @Mapping(target = "code", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    void updateRoleFromRequest(RoleRequest request, @MappingTarget Role role);

}
