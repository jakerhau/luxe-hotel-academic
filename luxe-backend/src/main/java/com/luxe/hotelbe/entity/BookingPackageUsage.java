package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Entity
@Table(name = "booking_package_usage")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BookingPackageUsage {
    /**
     * BookingPackageUsage: Theo dõi mức sử dụng hạng mục gói cho booking.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (FK)
     * - itemType: Loại hạng mục (khớp với PackageItem.itemType)
     * - usedAmount: Số lượng đã sử dụng
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @Column(name = "item_type", nullable = false)
    private String itemType;

    @Column(name = "used_amount", nullable = false, precision = 14, scale = 2)
    private BigDecimal usedAmount = BigDecimal.ZERO;
}
