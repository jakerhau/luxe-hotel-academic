package com.luxe.hotelbe.dto.request;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class CardSetupRequest {
    private String cardCode;
    private String entryCode;
    private Long hotelId;
}
