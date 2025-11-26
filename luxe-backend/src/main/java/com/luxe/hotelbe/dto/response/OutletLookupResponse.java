package com.luxe.hotelbe.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OutletLookupResponse {
    /**
     * Response cho lookup room - trả về thông tin booking và folio
     */
    private Long bookingId;
    private String bookingCode;
    private Long folioId;
    private String customerName;
    private String roomNumber;
    private String roomTypeName;
    private Boolean canCharge; // Có thể ghi nợ vào phòng
}

