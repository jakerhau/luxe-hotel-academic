package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "inventory_ledger")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class InventoryLedger {
    /**
     * InventoryLedger: Sổ cái biến động tồn phòng theo ngày.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - roomType: Loại phòng (FK)
     * - hold: Tham chiếu tới hold (nếu là giữ phòng)
     * - date: Ngày áp dụng
     * - holdDelta: Số lượng giữ (+) hoặc giải phóng (-)
     * - bookDelta: Số lượng đặt thật (+) hoặc hủy (-)
     * - createdAt/updatedAt: Dấu thời gian hệ thống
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
    @JoinColumn(name = "hold_id")
    private Hold hold;

    @Column(nullable = false)
    private LocalDate date;

    @Column(name = "hold_delta", nullable = false)
    private Integer holdDelta = 0;

    @Column(name = "book_delta", nullable = false)
    private Integer bookDelta = 0;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
