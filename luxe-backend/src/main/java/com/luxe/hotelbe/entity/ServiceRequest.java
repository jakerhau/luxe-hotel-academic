package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "service_requests")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ServiceRequest {
    /**
     * ServiceRequest: Yêu cầu dịch vụ từ khách.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (FK)
     * - customerNote: Ghi chú của khách
     * - category: Nhóm dịch vụ (HK, MAINTENANCE...)
     * - state: Trạng thái (OPEN/IN_PROGRESS/DONE...)
     * - createdAt/updatedAt: Dấu thời gian
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @Column(name = "customer_note")
    private String customerNote;

    @Column(nullable = false)
    private String category;

    @Column(nullable = false)
    private String state = "OPEN";

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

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
