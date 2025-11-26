package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class CheckinRequest {
    Long roomId;  // ID của phòng cụ thể cần gán cho booking
    List<Long> cardIds;  // Danh sách ID của các thẻ từ cần kích hoạt cho booking
}

