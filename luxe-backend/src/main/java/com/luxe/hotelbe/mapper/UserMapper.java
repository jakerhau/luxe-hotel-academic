package com.luxe.hotelbe.mapper;

import com.luxe.hotelbe.dto.request.CreateUserRequest;
import com.luxe.hotelbe.dto.response.UserAuthResponse;
import com.luxe.hotelbe.entity.User;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring", uses = RoleMapper.class)
public interface UserMapper {
    public User toUser(CreateUserRequest createUserRequest);
    
    @Mapping(target = "hotelId", source = "hotel.id")
    @Mapping(target = "hotelName", source = "hotel.name")
    @Mapping(target = "roleCode", source = "role.code")
    @Mapping(target = "roleName", source = "role.name")
    public UserAuthResponse toUserResponse(User user);

}
