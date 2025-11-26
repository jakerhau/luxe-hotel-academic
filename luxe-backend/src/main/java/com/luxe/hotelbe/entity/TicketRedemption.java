package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "ticket_redemptions")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class TicketRedemption {
    /**
     * TicketRedemption: Lượt sử dụng/đổi phiếu dịch vụ.
     * - id: Khóa chính tự tăng
     * - ticket: Phiếu dịch vụ (FK)
     * - redeemedAt: Thời điểm sử dụng
     * - amount: Số lượng/giá trị quy đổi
     * - location: Địa điểm sử dụng
     * - staffUser: Nhân viên xác nhận (FK)
     * - note: Ghi chú
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ticket_id", nullable = false)
    private ServiceTicket ticket;

    @Column(name = "redeemed_at", nullable = false)
    private LocalDateTime redeemedAt;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal amount = BigDecimal.ONE;

    private String location;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "staff_user_id")
    private User staffUser;

    private String note;

    @PrePersist
    protected void onCreate() {
        if (redeemedAt == null) {
            redeemedAt = LocalDateTime.now();
        }
    }
}
