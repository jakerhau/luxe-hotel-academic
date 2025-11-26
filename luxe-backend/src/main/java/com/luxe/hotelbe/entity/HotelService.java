package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * HotelService: Dịch vụ khách sạn (spa, buffet, tour, etc.)
 * - id: Khóa chính tự tăng
 * - hotel: Khách sạn sở hữu dịch vụ (FK)
 * - name: Tên dịch vụ
 * - description: Mô tả chi tiết
 * - coverImage: URL ảnh đại diện
 * - status: Trạng thái (AVAILABLE, FULL, DISABLED)
 * - price: Giá dịch vụ
 * - pricingModel: Mô hình tính giá (PER_PERSON, PER_BOOKING, BUNDLE)
 * - maxCapacity: Sức chứa tối đa
 * - bookingDiscount: Phần trăm giảm giá khi đặt cùng phòng
 * - isActive: Xóa mềm
 */
@Entity
@Table(name = "hotel_services")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HotelService {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @Column(nullable = false)
    private String name;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "cover_image")
    private String coverImage;

    @Column(nullable = false)
    private String status = "AVAILABLE"; // AVAILABLE, FULL, DISABLED

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal price = BigDecimal.ZERO;

    @Column(name = "pricing_model", nullable = false)
    private String pricingModel = "PER_PERSON"; // PER_PERSON, PER_BOOKING, BUNDLE

    @Column(name = "max_capacity")
    private Integer maxCapacity;

    @Column(name = "booking_discount", precision = 5, scale = 2)
    private BigDecimal bookingDiscount = BigDecimal.ZERO; // Phần trăm giảm giá (0-100)

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    // Check constraint: status in ('AVAILABLE','FULL','DISABLED')
}
