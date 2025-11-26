package com.luxe.hotelbe.entity;

import com.luxe.hotelbe.constant.State;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "rooms",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "number"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Room {
    /**
     * Room: Phòng cụ thể thuộc 1 khách sạn và loại phòng.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn sở hữu phòng (FK)
     * - roomType: Loại phòng (FK)
     * - number: Số phòng duy nhất trong phạm vi 1 khách sạn
     * - state: Trạng thái phòng (AVAILABLE, OCCUPIED, DIRTY, CLEAN, OOO, OOS)
     * - floor: Tầng
     * - entryCode: Mã vào phòng (nếu có)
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
    private String number;

    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private State state = State.AVAILABLE;

    private String floor;

    @Column(name = "entry_code")
    private String entryCode;

    // Check constraint handled at database level
    // constraint chk_room_state check (state in (AVAILABLE, OCCUPIED, OOO, OOS))

    @PrePersist
    private void prePersist() {
        if (this.number == null || this.number.isBlank()) {
            this.number = "R-" + (int)(Math.random() * 10000);
        }
    }

}
