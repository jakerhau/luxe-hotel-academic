package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

import java.math.BigDecimal;

@Data
@Builder
public class AddFolioChargeRequest {
    private String description;
    private BigDecimal amount;
    private BigDecimal qty;
}

