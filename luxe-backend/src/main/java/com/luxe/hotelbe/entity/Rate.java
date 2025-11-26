package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "rates",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "room_type_id", "rate_plan_id", "date"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Rate {
    /**
     * Rate: Giá bán theo ngày cho một RatePlan của RoomType.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - roomType: Loại phòng (FK)
     * - ratePlan: Gói giá (FK)
     * - date: Ngày áp dụng giá
     * - price: Giá phòng
     * - currency: Tiền tệ (mặc định VND)
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_type_id", nullable = false)
    private RoomType roomType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rate_plan_id", nullable = false)
    private RatePlan ratePlan;

    @Column(nullable = false)
    private LocalDate date;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal price;

    @Column(nullable = false)
    private String currency = "VND";
}
