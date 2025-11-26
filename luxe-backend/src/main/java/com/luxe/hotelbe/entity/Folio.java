package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Entity
@Table(name = "folios")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Folio {
    /**
     * Folio: Sổ tài chính gắn với một booking.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (1-1)
     * - state: Trạng thái sổ (OPEN/CLOSED)
     * - total/currency: Tổng tiền và tiền tệ
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false, unique = true)
    private Booking booking;

    @Column(nullable = false)
    private String state = "OPEN";

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal total = BigDecimal.ZERO;

    @Column(nullable = false)
    private String currency = "VND";
}
