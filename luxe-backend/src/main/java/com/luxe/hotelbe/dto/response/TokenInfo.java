package com.luxe.hotelbe.dto.response;

import java.util.Date;

public record TokenInfo(String token, Date expires) {
}
