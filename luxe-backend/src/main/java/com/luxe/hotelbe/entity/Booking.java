package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "bookings")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Booking {
    /**
     * Booking: Đơn đặt phòng của khách.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - code: Mã đặt phòng duy nhất
     * - customer: Khách hàng (FK, tùy chọn)
     * - channel: Kênh bán (DIRECT/OTA...)
     * - state: Trạng thái đặt phòng (RESERVED...)
     * - roomType/ratePlan/hotelService: Thông tin sản phẩm đặt
     * - checkinDate/checkoutDate: Ngày ở
     * - adults/children: Số lượng khách
     * - totalPrice/currency: Tổng tiền và tiền tệ
     * - policySnapshotJson: Snapshot chính sách tại thời điểm đặt
     * - hold: Tham chiếu đến hold nếu đặt qua hold
     * - createdAt: Thời điểm tạo
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @Column(unique = true, nullable = false)
    private String code;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private Customer customer;

    @Column(nullable = false)
    private String channel = "DIRECT";

    @Column(nullable = false)
    private String state = "RESERVED";

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "room_type_id")
    private RoomType roomType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rate_plan_id")
    private RatePlan ratePlan;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_service_id")
    private HotelService hotelService;

    @Column(name = "checkin_date", nullable = false)
    private LocalDate checkinDate;

    @Column(name = "checkout_date", nullable = false)
    private LocalDate checkoutDate;

    @Column(nullable = false)
    private Integer adults = 2;

    @Column(nullable = false)
    private Integer children = 0;

    @Column(name = "total_price", nullable = false, precision = 14, scale = 2)
    private BigDecimal totalPrice = BigDecimal.ZERO;

    @Column(nullable = false)
    private String currency = "VND";

    @Column(name = "policy_snapshot_json", nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    @ColumnDefault("'{}'::jsonb")
    private String policySnapshotJson = "{}";

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hold_id")
    private Hold hold;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}
