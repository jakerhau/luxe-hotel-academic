package com.luxe.hotelbe.service;

import java.util.List;

public interface CardService {
    /**
     * Kích hoạt thẻ từ cho booking
     */
    void activateCardsForBooking(Long bookingId, List<Long> cardIds, Long roomId);

    /**
     * Vô hiệu hóa tất cả thẻ từ của booking
     */
    void deactivateCardsForBooking(Long bookingId, String note);

    /**
     * Thu hồi một thẻ cụ thể của booking
     */
    void revokeCard(Long bookingId, Long cardId, String reason);

    /**
     * Cập nhật phòng cho tất cả thẻ từ của booking
     */
    void updateCardAssignmentsRoom(Long bookingId, Long newRoomId);

    /**
     * Gán 1 thẻ vào một lượt lưu trú (room stay)
     */
    void assignCardToStay(Long stayId, String cardNumber);
}

