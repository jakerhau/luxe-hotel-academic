package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "booking_guests")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BookingGuest {
    /**
     * BookingGuest: Khách gắn với một booking.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (FK)
     * - customer: Khách hàng (FK, tùy chọn)
     * - fullName: Tên hiển thị khách
     * - role: Vai trò trong booking (BOOKER/MEMBER/CHILD)
     * - note: Ghi chú
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private Customer customer;

    @Column(name = "full_name", nullable = false)
    private String fullName;

    @Column(nullable = false)
    private String role = "MEMBER"; // BOOKER | MEMBER | CHILD

    private String note;
}
