package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RoomAvailabilityViewResponse {
    
    private Long hotelId;
    private Long roomTypeId;
    private String roomTypeName;
    private Integer capacity;
    private List<String> amenities;
    private String description;
    private String coverImage;
    private List<String> galleryImages;
    private Integer totalInventory;
    private Integer holdDelta;
    private Integer bookDelta;
    private Integer availableRooms;
    private BigDecimal price;
    private Long ratePlanId;
    private String ratePlanName;
    private String ratePlanCode;
    private Integer minLos;
    private Integer maxLos;
    private Boolean cta;
    private Boolean ctd;
    private Boolean stopSellDirect;
    private Boolean stopSellOta;
}
