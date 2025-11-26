package com.luxe.hotelbe.service;


import com.luxe.hotelbe.dto.request.RequestToken;
import com.luxe.hotelbe.dto.response.AuthenticateResponse;
import com.luxe.hotelbe.dto.response.TokenInfo;
import com.nimbusds.jwt.SignedJWT;
import com.luxe.hotelbe.entity.User;

public interface JwtService {
    AuthenticateResponse refreshToken (RequestToken refreshToken);
    Boolean verifyToken (RequestToken token);
    TokenInfo generateToken (User user);
    SignedJWT verify(String token);
}
