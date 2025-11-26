package com.luxe.hotelbe.dto.response;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Data;
import lombok.experimental.FieldDefaults;

import java.util.Date;

@Data
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class AuthenticateResponse {
    String token;
    Date expires;
    Integer port; // Port của staff (nếu có)
    UserAuthResponse user; // Thông tin người dùng trả về cho client
}
