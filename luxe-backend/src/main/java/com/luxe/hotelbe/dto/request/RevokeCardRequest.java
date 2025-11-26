package com.luxe.hotelbe.dto.request;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class RevokeCardRequest {
    Long cardId;  // ID của thẻ từ cần vô hiệu hóa
    String reason;  // Lý do (mất thẻ, etc.)
}

