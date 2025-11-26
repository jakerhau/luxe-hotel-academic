package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "restrictions",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "room_type_id", "date", "scope"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Restriction {
    /**
     * Restriction: Quy định bán phòng theo ngày.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - roomType: Loại phòng (FK)
     * - date: Ngày áp dụng
     * - minLos/maxLos: Số đêm tối thiểu/tối đa
     * - cta/ctd: Cho phép đến/đi trong ngày
     * - stopSellDirect/stopSellOta: Ngừng bán theo kênh
     * - autoCloseThreshold: Ngưỡng tự động đóng bán
     * - scope: Phạm vi áp dụng (ALL/DIRECT/OTA)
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

    @Column(nullable = false)
    private LocalDate date;

    @Column(name = "min_los")
    private Integer minLos;

    @Column(name = "max_los")
    private Integer maxLos;

    private Boolean cta;

    private Boolean ctd;

    @Column(name = "stop_sell_direct")
    private Boolean stopSellDirect = false;

    @Column(name = "stop_sell_ota")
    private Boolean stopSellOta = false;

    @Column(name = "auto_close_threshold")
    private Integer autoCloseThreshold;

    @Column(nullable = false)
    private String scope = "ALL";

    // Check constraint: scope in ('ALL','DIRECT','OTA')
}
