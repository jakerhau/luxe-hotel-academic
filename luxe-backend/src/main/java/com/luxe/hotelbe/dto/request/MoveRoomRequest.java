package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class MoveRoomRequest {
    Long fromRoomId;  // ID của phòng hiện tại
    Long toRoomId;    // ID của phòng muốn chuyển đến
    String reason;    // Lý do chuyển phòng
}

