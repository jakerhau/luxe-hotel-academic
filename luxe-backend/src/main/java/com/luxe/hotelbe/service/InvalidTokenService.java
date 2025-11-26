package com.luxe.hotelbe.service;

import com.luxe.hotelbe.entity.InvalidToken;

public interface InvalidTokenService {
    void createInvalidToken(InvalidToken invalidToken);
    Boolean existsInvalidToken(String id);
}
