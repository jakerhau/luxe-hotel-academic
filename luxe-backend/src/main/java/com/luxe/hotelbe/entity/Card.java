package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "cards",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "card_code"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Card {
    /**
     * Card: Thẻ cửa/ra vào dùng cho phòng hoặc khách.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - cardCode: Mã thẻ duy nhất trong khách sạn
     * - entryCode: Mã vào phòng (nếu có)
     * - expired: Thời điểm hết hạn
     * - state: Trạng thái thẻ (ACTIVE/INACTIVE...)
     * - createdAt/updatedAt: Dấu thời gian
     * - note: Ghi chú
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @Column(name = "card_code", nullable = false)
    private String cardCode;

    @Column(name = "entry_code")
    private String entryCode;

    private LocalDateTime expired;

    @Column(nullable = false)
    private String state = "INACTIVE";

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    private String note;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
