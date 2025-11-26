package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "users")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class User {
    /**
     * User: Nhân viên/hệ thống đăng nhập quản trị.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - role: Vai trò (FK -> Role)
     * - citizenId/email/phone: Thông tin định danh & liên hệ
     * - passwordHash: Mật khẩu băm
     * - fullName: Họ tên
     * - isActive: Trạng thái hoạt động
     * - createdAt: Thời điểm tạo
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "roleCode", referencedColumnName = "code")
    private Role role;

    @Column(name = "citizenId", unique = true)
    private String citizenId;

    @Column(unique = true)
    private String email;

    private String phone;

    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Column(name = "full_name", nullable = false)
    private String fullName;

    // Chỉ áp dụng cho nhân viên (staff). Null với CUSTOMER
    @Column(name = "port", unique = true)
    private Integer port;

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
