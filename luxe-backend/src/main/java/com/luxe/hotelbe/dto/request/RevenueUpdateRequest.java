package com.luxe.hotelbe.dto.request;

import lombok.Data;

import java.util.List;

@Data
public class RevenueUpdateRequest {
    private List<RevenueUpdateItem> updates;
}
