package com.luxe.hotelbe.dto.request;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LookupRoomRequest {
    /**
     * Lookup có thể bằng:
     * - roomNumber: Số phòng (ví dụ: "101")
     * - cardCode: Mã thẻ từ (ví dụ: "CARD123")
     */
    private String roomNumber;
    private String cardCode;
}

