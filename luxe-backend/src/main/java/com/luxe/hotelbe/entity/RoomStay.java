package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "room_stays",
       uniqueConstraints = {
           @UniqueConstraint(columnNames = {"booking_id", "date"}),
           @UniqueConstraint(columnNames = {"room_id", "date"})
       })
@Data
@NoArgsConstructor
@AllArgsConstructor
public class RoomStay {
    /**
     * RoomStay: Bản ghi chiếm phòng theo ngày.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (FK)
     * - room: Phòng (FK)
     * - date: Ngày chiếm phòng
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_id", nullable = false)
    private Room room;

    @Column(nullable = false)
    private LocalDate date;
}
