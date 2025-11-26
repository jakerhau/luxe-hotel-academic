package com.luxe.hotelbe.service;

import com.luxe.hotelbe.entity.Folio;
import com.luxe.hotelbe.entity.FolioLine;

import java.math.BigDecimal;
import java.util.Optional;

public interface FolioService {
    /**
     * Tạo Folio mới cho booking với payment
     */
    Folio createFolioForPayment(Long bookingId, Long paymentId);

    /**
     * Đóng Folio của booking
     */
    void closeFolio(Long bookingId);

    /**
     * Lấy Folio theo booking ID
     */
    Optional<Folio> getFolioByBookingId(Long bookingId);

    /**
     * Thêm charge vào Folio (ví dụ: minibar, dịch vụ phòng)
     */
    FolioLine addChargeToFolio(Long bookingId, String description, BigDecimal amount, BigDecimal qty);
}

