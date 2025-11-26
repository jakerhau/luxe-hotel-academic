package com.luxe.hotelbe.dto.request;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;

@Data
public class AssignCardRequest {
    @JsonProperty("card_number")
    private String cardNumber;
}


