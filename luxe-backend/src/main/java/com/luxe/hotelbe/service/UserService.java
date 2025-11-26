package com.luxe.hotelbe.service;


import com.luxe.hotelbe.dto.request.CreateUserRequest;
import com.luxe.hotelbe.dto.response.UserAuthResponse;
import com.luxe.hotelbe.dto.request.UpdateUserRequest;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ChangePasswordRequest;
import com.luxe.hotelbe.entity.User;

import java.util.List;
import java.util.Optional;

public interface UserService {
    User save(User user);
    UserAuthResponse create(CreateUserRequest request);
    UserAuthResponse update(Long id, UpdateUserRequest request);
    void resetPassword(Long id, ResetPasswordRequest request);
    void changePassword(Long id, ChangePasswordRequest request);
    Optional<User> findByEmail(String email);
    Optional<User> findById(Long id);
    UserAuthResponse findUserResponseByEmail(String email);
    UserAuthResponse findUserResponseById(Long id);
    Boolean existsByEmail(String email);
    Boolean existsByCitizenId(String citizenId);
    Boolean existsByPhone(String phone);
    void delete (Long id);

    List<User> findAll();
    List<UserAuthResponse> findAllUserResponses();

}
