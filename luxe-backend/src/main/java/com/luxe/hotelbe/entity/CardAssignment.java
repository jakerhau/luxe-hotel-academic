package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "card_assignments",
       uniqueConstraints = @UniqueConstraint(columnNames = {"card_id", "booking_id", "assigned_at"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CardAssignment {
    /**
     * CardAssignment: Gán thẻ cho booking/phòng/khách.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - card: Thẻ (FK)
     * - booking: Đơn đặt phòng (FK)
     * - room: Phòng (FK)
     * - customer: Khách (FK)
     * - assignedAt/expiresAt: Thời điểm gán/hết hạn
     * - state: Trạng thái gán (ASSIGNED/RETURNED/EXPIRED/REVOKED)
     * - note: Ghi chú
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id")
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "card_id")
    private Card card;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id")
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_id")
    private Room room;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private Customer customer;

    @Column(name = "assigned_at", nullable = false)
    private LocalDateTime assignedAt;

    @Column(name = "expires_at")
    private LocalDateTime expiresAt;

    @Column(nullable = false)
    private String state = "ASSIGNED"; // ASSIGNED | RETURNED | EXPIRED | REVOKED

    private String note;

    @PrePersist
    protected void onCreate() {
        if (assignedAt == null) {
            assignedAt = LocalDateTime.now();
        }
    }
}
