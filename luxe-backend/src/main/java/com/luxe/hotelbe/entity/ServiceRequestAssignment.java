package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "service_request_assignments")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ServiceRequestAssignment {
    /**
     * ServiceRequestAssignment: Phân công yêu cầu dịch vụ cho nhân viên.
     * - id: Khóa chính tự tăng
     * - serviceRequest: Yêu cầu dịch vụ (FK)
     * - staffUser: Nhân viên phụ trách (FK)
     * - priority: Mức ưu tiên (1 cao nhất)
     * - assignedAt/resolvedAt/slaDueAt: Mốc thời gian
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "service_request_id", nullable = false)
    private ServiceRequest serviceRequest;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "staff_user_id", nullable = false)
    private User staffUser;

    @Column(nullable = false)
    private Integer priority = 3; // 1 highest priority

    @Column(name = "assigned_at", nullable = false)
    private LocalDateTime assignedAt;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;

    @Column(name = "sla_due_at")
    private LocalDateTime slaDueAt;

    @PrePersist
    protected void onCreate() {
        if (assignedAt == null) {
            assignedAt = LocalDateTime.now();
        }
    }
}
