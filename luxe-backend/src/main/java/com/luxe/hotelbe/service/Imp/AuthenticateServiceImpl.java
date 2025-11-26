package com.luxe.hotelbe.service.Imp;


import com.luxe.hotelbe.dto.request.LoginRequest;
import com.luxe.hotelbe.dto.request.RegisterRequest;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ForgotPasswordRequest;
import com.luxe.hotelbe.dto.response.AuthenticateResponse;
import com.luxe.hotelbe.entity.User;
import com.luxe.hotelbe.entity.Role;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Customer;
import com.luxe.hotelbe.entity.InvalidToken;
import com.luxe.hotelbe.dto.request.RequestToken;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RoleRepository;
import com.luxe.hotelbe.repository.CustomerRepository;
import com.luxe.hotelbe.service.AuthenticateService;
import com.luxe.hotelbe.service.InvalidTokenService;
import com.luxe.hotelbe.service.JwtService;
import com.luxe.hotelbe.service.UserService;
import com.nimbusds.jwt.SignedJWT;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.Optional;


@Slf4j
@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AuthenticateServiceImpl implements AuthenticateService {

    UserService userService;
    PasswordEncoder passwordEncoder;
    InvalidTokenService invalidTokenService;
    JwtService jwtService;
    HotelRepository hotelRepository;
    RoleRepository roleRepository;
    CustomerRepository customerRepository;


    @Override
    public AuthenticateResponse login(LoginRequest loginRequest) {
        User user = userService.findByEmail(loginRequest.getEmail())
            .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Chỉ cho phép đăng nhập với vai trò Customer
        if (!"CUSTOMER".equalsIgnoreCase(user.getRole().getName())) {
            throw new AppException(ErrorCode.UNAUTHORIZED);
        }

        boolean passwordMatch = passwordEncoder.matches(loginRequest.getPassword(), user.getPasswordHash());
        if (!passwordMatch) {
            throw new AppException(ErrorCode.INVALID_USERNAME_OR_PASSWORD);
        }

        if (!user.getIsActive()) {
            throw new AppException(ErrorCode.ACCOUNT_DISABLED);
        }

        var token = jwtService.generateToken(user);

        return AuthenticateResponse.builder()
                .token(token.token())
                .expires(token.expires())
                .user(userService.findUserResponseById(user.getId()))
                .build();
    }

    @Override
    public AuthenticateResponse staffLogin(LoginRequest loginRequest) {
        User user = userService.findByEmail(loginRequest.getEmail()).orElseThrow(()-> new AppException(ErrorCode.NOT_FOUND));
        boolean passwordMatch = passwordEncoder.matches(loginRequest.getPassword(), user.getPasswordHash());
        if (!passwordMatch) {
            throw new AppException(ErrorCode.INVALID_USERNAME_OR_PASSWORD);
        }

        // Validate user is active
        if (!user.getIsActive()) {
            throw new AppException(ErrorCode.ACCOUNT_DISABLED);
        }

        var token = jwtService.generateToken(user);

        return AuthenticateResponse.builder()
                .token(token.token())
                .expires(token.expires())
                .port(user.getPort())
                .user(userService.findUserResponseById(user.getId()))
                .build();
    }

    @Override
    public void logout(RequestToken request) {
        try{
            SignedJWT signedJWT = jwtService.verify(request.getToken());
            String tokenId = signedJWT.getJWTClaimsSet().getJWTID();
            Date expireTime = signedJWT.getJWTClaimsSet().getExpirationTime();

            InvalidToken invalidToken = InvalidToken.builder()
                    .id(tokenId)
                    .expiresTime(expireTime)
                    .build();

            invalidTokenService.createInvalidToken(invalidToken);
        }catch (Exception e){
            log.error("Logout failed: {}", e.getMessage());
            throw new AppException(ErrorCode.AUTHENTICATION_FAILED);
        }
    }

    @Override
    @Transactional
    public AuthenticateResponse register(RegisterRequest request) {
        // Check if email already exists
        if (userService.existsByEmail(request.getEmail())) {
            throw new AppException(ErrorCode.EMAIL_EXISTED);
        }

        // Check if phone already exists
        if (userService.existsByPhone(request.getPhone())) {
            throw new AppException(ErrorCode.PHONE_EXISTED);
        }

        // Get CUSTOMER role
        Role customerRole = roleRepository.findByName("Customer");
        if (customerRole == null) {
            throw new AppException(ErrorCode.ROLE_NAME_NOT_FOUND);
        }

        // Get first active hotel (default hotel for customers)
        Hotel defaultHotel = hotelRepository.findByIsActiveTrue().stream()
                .findFirst()
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));

        // Create user
        User user = new User();
        user.setEmail(request.getEmail());
        user.setFullName(request.getFullName());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setPhone(request.getPhone());
        user.setCitizenId(null); // citizenId will be collected during check-in/check-out
        user.setRole(customerRole);
        user.setHotel(defaultHotel);
        user.setIsActive(true);

        // Save user
        User savedUser = userService.save(user);

        Optional<Customer> existingCustomer = customerRepository.findByEmail(user.getEmail());

        if (existingCustomer.isPresent()) {
            existingCustomer.get().setUser(savedUser);
            customerRepository.save(existingCustomer.get());
            log.info("Existing customer record updated with user ID: {}", savedUser.getEmail());
        }
        else {
            log.info("New customer record will be created for user: {}", savedUser.getEmail());
            // Create corresponding customer record
            Customer customer = new Customer();
            customer.setUser(savedUser);
            customer.setFullName(request.getFullName());
            customer.setEmail(request.getEmail());
            customer.setPhone(request.getPhone());
            customer.setIsActive(true);

            customerRepository.save(customer);
        }

        log.info("Customer registered successfully: {}", savedUser.getEmail());

        // Generate token
        var token = jwtService.generateToken(savedUser);

        return AuthenticateResponse.builder()
                .token(token.token())
                .expires(token.expires())
                .user(userService.findUserResponseById(savedUser.getId()))
                .build();
    }

    @Override
    @Transactional
    public Boolean resetPassword(ResetPasswordRequest request) {
        // Demo verification code - in production this would be sent via email and stored in Redis
        if (!"123456".equals(request.getVerificationCode())) {
            throw new AppException(ErrorCode.INVALID_VERIFICATION_CODE);
        }

        // Find user by email
        User user = userService.findByEmail(request.getEmail())
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));

        // Update password
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userService.save(user);

        log.info("Password reset successfully for email: {}", request.getEmail());
        return true;
    }

    @Override
    @Transactional
    public Boolean forgotPassword(ForgotPasswordRequest request) {
        // Verify user exists
        User user = userService.findByEmail(request.getEmail())
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));

        // In production, send verification code via email
        // For demo, just log the code to console
        String verificationCode = "123456";
        
        if (request.getOtp().equals(verificationCode)) {
            log.info("Forgot password OTP verified for email: {}", request.getEmail());
            user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
            userService.save(user);
            log.info("Password updated successfully for email: {}", request.getEmail());
        } else {
            throw new AppException(ErrorCode.INVALID_VERIFICATION_CODE);
        }

        return true;
    }
}

