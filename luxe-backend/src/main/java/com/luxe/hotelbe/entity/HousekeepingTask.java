package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "housekeeping_tasks",
       uniqueConstraints = @UniqueConstraint(columnNames = {"room_id", "date", "type"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HousekeepingTask {
    /**
     * HousekeepingTask: Nhiệm vụ buồng phòng theo ngày.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - room: Phòng (FK)
     * - date: Ngày thực hiện
     * - type: Loại công việc (CLEAN/INSPECT/TURN_DOWN)
     * - state: Trạng thái (PENDING/IN_PROGRESS/DONE/SKIPPED)
     * - notes: Ghi chú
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

    @Column(nullable = false)
    private LocalDate date;

    @Column(nullable = false)
    private String type = "CLEAN"; // CLEAN | INSPECT | TURN_DOWN

    @Column(nullable = false)
    private String state = "PENDING"; // PENDING | IN_PROGRESS | DONE | SKIPPED

    private String notes;
}
