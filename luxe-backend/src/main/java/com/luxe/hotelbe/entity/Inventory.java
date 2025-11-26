package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "inventory",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "room_type_id", "date"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Inventory {
    /**
     * Inventory: Tồn phòng theo ngày ở cấp độ loại phòng.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - roomType: Loại phòng (FK)
     * - date: Ngày áp dụng
     * - allotment: Số lượng phòng có thể bán trong ngày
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

    @Column(nullable = false)
    private Integer allotment;
}
