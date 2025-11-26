package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.LocalDateTime;

@Entity
@Table(name = "card_usage_logs")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CardUsageLog {
    /**
     * CardUsageLog: Nhật ký sử dụng thẻ.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - card: Thẻ (FK)
     * - usageType: Loại sử dụng (ISSUE/OPEN/REVOKE...)
     * - usageTime: Thời điểm sử dụng
     * - room/serviceRequest: Bối cảnh sử dụng
     * - details: Chi tiết JSON
     * - createdAt: Thời điểm ghi log
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "card_id", nullable = false)
    private Card card;

    @Column(name = "usage_type", nullable = false)
    private String usageType;

    @Column(name = "usage_time", nullable = false)
    private LocalDateTime usageTime;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_id")
    private Room room;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "service_request_id")
    private ServiceRequest serviceRequest;

    @Column(nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    @ColumnDefault("'{}'::jsonb")
    private String details = "{}";

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (usageTime == null) {
            usageTime = LocalDateTime.now();
        }
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
