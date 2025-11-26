package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "holds")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Hold {
    /**
     * Hold: Bản ghi giữ phòng tạm thời nhằm tránh overbooking.
     * - id: Khóa chính tự tăng
     * - token: Mã token duy nhất đại diện cho hold
     * - hotel: Khách sạn (FK)
     * - roomType: Loại phòng (FK)
     * - ratePlan: Gói giá (FK)
     * - hotelService: Dịch vụ đính kèm (tùy chọn)
     * - checkinDate/checkoutDate: Khoảng ngày giữ phòng
     * - qty: Số lượng phòng giữ
     * - state: Trạng thái hold (mặc định ACTIVE)
     * - expiresAt: Thời điểm tự động hết hạn hold
     * - createdAt: Thời điểm tạo
     */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "token", unique = true, nullable = false)
    private String token;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_type_id", nullable = false)
    private RoomType roomType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rate_plan_id", nullable = false)
    private RatePlan ratePlan;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_service_id")
    private HotelService hotelService;

    @Column(name = "checkin_date", nullable = false)
    private LocalDate checkinDate;

    @Column(name = "checkout_date", nullable = false)
    private LocalDate checkoutDate;

    @Column(name = "qty", nullable = false)
    private Integer qty;

    @Column(name = "state", nullable = false)
    private String state = "ACTIVE";

    @Column(name = "expires_at", nullable = false)
    private LocalDateTime expiresAt;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        token = token == null ? java.util.UUID.randomUUID().toString() : token;
        expiresAt = expiresAt == null ? createdAt.plusMinutes(15) : expiresAt;
        state = state == null ? "ACTIVE" : state;
    }
}