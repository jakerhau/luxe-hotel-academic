package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.entity.InvalidToken;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.InvalidTokenRepository;
import com.luxe.hotelbe.service.InvalidTokenService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class InvalidTokenServiceImpl implements InvalidTokenService {

    InvalidTokenRepository invalidTokenRepository;


    @Override
    public void createInvalidToken(InvalidToken invalidToken) {
        if (invalidToken.getId().isEmpty()|| invalidToken.getExpiresTime() == null) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }
        invalidTokenRepository.save(invalidToken);
    }

    @Override
    public Boolean existsInvalidToken(String id) {
        return invalidTokenRepository.existsById(id);
    }
}
