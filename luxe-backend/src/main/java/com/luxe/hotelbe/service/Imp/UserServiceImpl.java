package com.luxe.hotelbe.service.Imp;


import com.luxe.hotelbe.dto.request.CreateUserRequest;
import com.luxe.hotelbe.dto.response.UserAuthResponse;
import com.luxe.hotelbe.dto.request.UpdateUserRequest;
import com.luxe.hotelbe.dto.request.ResetPasswordRequest;
import com.luxe.hotelbe.dto.request.ChangePasswordRequest;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Role;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.UserMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.RoleRepository;
import com.luxe.hotelbe.repository.UserRepository;
import com.luxe.hotelbe.service.UserService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.entity.User;

import java.util.List;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class UserServiceImpl implements UserService {
    UserRepository userRepository;
    HotelRepository hotelRepository;
    RoleRepository roleRepository;
    UserMapper userMapper;
    PasswordEncoder passwordEncoder;

    @Override
    public User save(User user) {
        return userRepository.save(user);
    }

    @Override
    @Transactional
    public UserAuthResponse create(CreateUserRequest request) {
        if (existsByEmail(request.getEmail())) {
            throw new AppException(ErrorCode.EMAIL_EXISTED);
        }

        User user = null;
        try {
            user = userMapper.toUser(request);
            user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
            user.setIsActive(true);
            
            // Set hotel
            if (request.getHotelId() != null) {
                Hotel hotel = hotelRepository.findById(request.getHotelId())
                        .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));
                user.setHotel(hotel);
            }
            
            // Validate roleName presence
            if (request.getRoleName() == null || request.getRoleName().isBlank()) {
                throw new AppException(ErrorCode.BAD_REQUEST);
            }

            // Resolve role by name
            Role role = roleRepository.findByName(request.getRoleName());
            if (role == null) {
                throw new AppException(ErrorCode.NOT_FOUND);
            }
            user.setRole(role);

            // Determine if role can have port (only OUTLET_STAFF and FRONT_DESK)
            String roleName = request.getRoleName().toUpperCase();
            boolean canHavePort = roleName.contains("OUTLET") || roleName.contains("FRONT");
            
            // Handle port assignment
            if (canHavePort) {
                // Only OUTLET_STAFF or FRONT_DESK can have port
                if (request.getPort() != null) {
                    // Validate port is >= 10001
                    if (request.getPort() < 10001) {
                        throw new AppException(ErrorCode.BAD_REQUEST);
                    }
                    // Check if port already exists
                    if (userRepository.findByPort(request.getPort()).isPresent()) {
                        throw new AppException(ErrorCode.BAD_REQUEST); // Port already in use
                    }
                    user.setPort(request.getPort());
                } else {
                    // Auto-assign next available port starting from 10001
                    Integer maxPort = userRepository.findMaxPort(10001);
                    int nextPort = (maxPort != null && maxPort >= 10001) ? maxPort + 1 : 10001;
                    user.setPort(nextPort);
                }
            } else {
                // Other roles must not have port
                if (request.getPort() != null) {
                    throw new AppException(ErrorCode.BAD_REQUEST); // Only OUTLET/FRONT_DESK can have port
                }
                user.setPort(null);
            }
            
            user.setCitizenId(request.getCitizenId());
            user.setPhone(request.getPhone());
            
            user = userRepository.save(user);

            return userMapper.toUserResponse(user);
        } catch (AppException e) {
            log.info("Rollback user creation due to error: {}", e.getErrorCode());
            if (user != null) {
                userRepository.delete(user);
            }
            throw new AppException(e.getErrorCode());
        }
    }

    @Override
    @Transactional
    public UserAuthResponse update(Long id, UpdateUserRequest request) {
        User user = userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));

        // Update basic fields
        if (request.getFullName() != null) {
            user.setFullName(request.getFullName());
        }
        if (request.getPhone() != null) {
            user.setPhone(request.getPhone());
        }

        // Update hotel if provided
        if (request.getHotelId() != null) {
            Hotel hotel = hotelRepository.findById(request.getHotelId())
                    .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));
            user.setHotel(hotel);
        }

        // Determine target role
        Role targetRole = user.getRole();
        boolean roleChanged = false;
        if (request.getRoleName() != null && !request.getRoleName().isBlank()) {
            Role role = roleRepository.findByName(request.getRoleName());
            if (role == null) {
                throw new AppException(ErrorCode.NOT_FOUND);
            }
            targetRole = role;
            roleChanged = true;
        }

        // Check if target role can have port (only OUTLET_STAFF or FRONT_DESK)
        String targetRoleName = targetRole.getName().toUpperCase();
        boolean targetCanHavePort = targetRoleName.contains("OUTLET") || targetRoleName.contains("FRONT");

        // Handle port rules
        if (request.getPort() != null) {
            // Port provided - validate and check uniqueness
            if (!targetCanHavePort) {
                throw new AppException(ErrorCode.BAD_REQUEST); // Only OUTLET/FRONT_DESK can have port
            }
            if (request.getPort() < 10001) {
                throw new AppException(ErrorCode.BAD_REQUEST); // Invalid port
            }
            // Allow keeping same port; check uniqueness only if changing
            if (!request.getPort().equals(user.getPort())) {
                if (userRepository.findByPort(request.getPort()).isPresent()) {
                    throw new AppException(ErrorCode.BAD_REQUEST); // Port already in use
                }
            }
            user.setPort(request.getPort());
        } else {
            // Port not provided
            if (roleChanged) {
                // Role is changing
                if (targetCanHavePort) {
                    // Changing to OUTLET/FRONT_DESK and no port provided - auto-assign
                    Integer maxPort = userRepository.findMaxPort(10001);
                    int nextPort = (maxPort != null && maxPort >= 10001) ? maxPort + 1 : 10001;
                    user.setPort(nextPort);
                } else {
                    // Changing to a role that cannot have port - clear it
                    user.setPort(null);
                }
            }
            // If role not changing, keep existing port
        }

        // Apply role change
        if (roleChanged) {
            user.setRole(targetRole);
        }

        User saved = userRepository.save(user);
        return userMapper.toUserResponse(saved);
    }

    @Override
    public Optional<User> findByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    @Override
    public Optional<User> findById(Long id) {
        return userRepository.findById(id);
    }

    @Override
    @Transactional(readOnly = true)
    public UserAuthResponse findUserResponseByEmail(String email) {
        User user = userRepository.findByEmail(email).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        return userMapper.toUserResponse(user);
    }

    @Override
    @Transactional(readOnly = true)
    public UserAuthResponse findUserResponseById(Long id) {
        User user = userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        return userMapper.toUserResponse(user);
    }


    @Override
    public Boolean existsByEmail(String email) {
        // Chỉ kiểm tra email của các user đang active
        // Cho phép tái tạo user với email đã từng bị soft delete
        return userRepository.findByEmailAndIsActiveTrue(email).isPresent();
    }

    @Override
    public Boolean existsByCitizenId(String citizenId) {
        return citizenId != null && userRepository.findByCitizenId(citizenId).isPresent();
    }

    @Override
    public Boolean existsByPhone(String phone) {
        return phone != null && userRepository.findByPhone(phone).isPresent();
    }

    @Override
    public void delete(Long id) {
        User user = userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        user.setIsActive(false);
        userRepository.save(user);
    }

    @Override
    public List<User> findAll() {
        return userRepository.findAll();
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserAuthResponse> findAllUserResponses() {
        List<User> users = userRepository.findByIsActiveTrue();
        return users.stream().map(userMapper::toUserResponse).toList();
    }

    @Override
    @Transactional
    public void resetPassword(Long id, ResetPasswordRequest request) {
        if (request.getNewPassword() == null || request.getNewPassword().isBlank()) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        User user = userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }

    @Override
    @Transactional
    public void changePassword(Long id, ChangePasswordRequest request) {
        if (request.getNewPassword() == null || request.getNewPassword().isBlank() ||
            request.getOldPassword() == null || request.getOldPassword().isBlank()
            || !request.getNewPassword().equals(request.getConfirmNewPassword())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        User user = userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        if (!passwordEncoder.matches(request.getOldPassword(), user.getPasswordHash())) {
            throw new AppException(ErrorCode.INVALID_USERNAME_OR_PASSWORD);
        }
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }
}
