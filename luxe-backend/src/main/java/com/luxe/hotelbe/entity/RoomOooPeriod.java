package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "room_ooo_periods",
       uniqueConstraints = @UniqueConstraint(columnNames = {"room_id", "start_date", "end_date"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class RoomOooPeriod {
    /**
     * RoomOooPeriod: Khoảng thời gian phòng OOO/OOS.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - room: Phòng (FK)
     * - startDate/endDate: Khoảng ngày OOO
     * - reason: Lý do (bảo trì, sửa chữa...)
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_id", nullable = false)
    private Room room;

    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;

    @Column(name = "end_date", nullable = false)
    private LocalDate endDate;

    private String reason;

    // Check constraint: start_date <= end_date (handled at database level)
}
