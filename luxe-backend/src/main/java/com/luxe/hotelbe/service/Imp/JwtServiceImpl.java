package com.luxe.hotelbe.service.Imp;


import com.luxe.hotelbe.config.JwtProperties;
import com.luxe.hotelbe.dto.request.RequestToken;
import com.luxe.hotelbe.dto.response.AuthenticateResponse;
import com.luxe.hotelbe.dto.response.TokenInfo;
import com.luxe.hotelbe.entity.InvalidToken;
import com.luxe.hotelbe.entity.User;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.service.InvalidTokenService;
import com.luxe.hotelbe.service.JwtService;
import com.luxe.hotelbe.service.UserService;
import com.nimbusds.jose.*;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import com.luxe.hotelbe.constant.ErrorCode;

import java.text.ParseException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.StringJoiner;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class JwtServiceImpl implements JwtService {

    JwtProperties jwtProperties;
    InvalidTokenService invalidTokenService;
    UserService userService;

    @Override
    public Boolean verifyToken(RequestToken request) {
        try{
            verify(request.getToken());
            return true;
        }catch (Exception e){
            log.error("Verify failed: {}",e.getMessage());
            return false;
        }
    }

    @Override
    public AuthenticateResponse refreshToken(RequestToken request) {
        try {
            SignedJWT signedJWT = verify(request.getToken());
            String tokenId = signedJWT.getJWTClaimsSet().getJWTID();
            Date expireTime = signedJWT.getJWTClaimsSet().getExpirationTime();

            InvalidToken invalidToken = InvalidToken.builder()
                    .id(tokenId)
                    .expiresTime(expireTime)
                    .build();

            invalidTokenService.createInvalidToken(invalidToken);

            Long userId = Long.valueOf(signedJWT.getJWTClaimsSet().getClaims().get("userId").toString());

            User user = userService.findById(userId).orElseThrow(()-> new AppException(ErrorCode.AUTHENTICATION_FAILED));

            TokenInfo tokenInfo = generateToken(user);

            return AuthenticateResponse.builder()
                    .token(tokenInfo.token())
                    .expires(tokenInfo.expires())
                    .build();

        }catch (Exception e){
            log.error(e.getMessage());
            throw new AppException(ErrorCode.AUTHENTICATION_FAILED);
        }
    }

    @Override
    public TokenInfo generateToken(User user){
        try{
            JWSHeader header = new JWSHeader(JWSAlgorithm.parse(jwtProperties.getAlgorithm()));

            Date issuedAt = new Date();
            Date expiresAt = new Date(
                    Instant.ofEpochMilli(issuedAt.getTime() + jwtProperties.getExpirationMs())
                            .truncatedTo(ChronoUnit.SECONDS)
                            .toEpochMilli());

            JWTClaimsSet claimsSet = new JWTClaimsSet.Builder()
                    .subject(user.getFullName())
                    .issuer("Luxe-hotel")
                    .issueTime(issuedAt)
                    .expirationTime(expiresAt)
                    .jwtID(UUID.randomUUID().toString())
                    .claim("scope", buildScope(user))
                    .claim("userId", user.getId())
                    .claim("email", user.getEmail())
                    .claim("role", user.getRole() != null ? user.getRole().getName() : null)
                    .build();

            Payload payload = new Payload(claimsSet.toJSONObject());

            JWSObject jwsObject = new JWSObject(header, payload);

            jwsObject.sign(new MACSigner(jwtProperties.getSecret().getBytes()));
            return new TokenInfo(jwsObject.serialize(), expiresAt);
        }catch (Exception e){
            log.error(e.getMessage());
            throw new AppException(ErrorCode.AUTHENTICATION_FAILED);
        }
    };

    private String buildScope(User user) {
        StringJoiner scopeJoiner = new StringJoiner(" ");
        if (user.getRole() != null) {
            scopeJoiner.add(user.getRole().getName());
        }
        return scopeJoiner.toString();
    }

    @Override
    public SignedJWT verify(String token) {
        try {
            SignedJWT signedJWT = SignedJWT.parse(token);
            Date expiresDate = signedJWT.getJWTClaimsSet().getExpirationTime();
            String tokenId = signedJWT.getJWTClaimsSet().getJWTID();
            Date now = new Date();

            // 1. Check expired
            if (expiresDate.before(now)) {
                throw new AppException(ErrorCode.TOKEN_EXPIRED);
            }

            // 2. Verify signature
            JWSVerifier verifier = new MACVerifier(jwtProperties.getSecret().getBytes());
            if (!signedJWT.verify(verifier)) {
                throw new AppException(ErrorCode.SIGNATURE_INVALID);
            }

            // 3. Check blacklist
            if (invalidTokenService.existsInvalidToken(tokenId)) {
                throw new AppException(ErrorCode.TOKEN_REVOKED);
            }

            return signedJWT;
        } catch (ParseException e) {
            throw new AppException(ErrorCode.TOKEN_MALFORMED);
        } catch (Exception e) {
            log.error(e.getMessage(), e);
            throw new AppException(ErrorCode.AUTHENTICATION_FAILED);
        }
    }


}
