package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "service_tickets")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ServiceTicket {
    /**
     * ServiceTicket: Phiếu dịch vụ/tiện ích dành cho khách.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng (FK)
     * - guest: Khách sử dụng (FK)
     * - hotelService: Dịch vụ khách sạn (FK)
     * - unit: Đơn vị
     * - allowance/remaining: Hạn mức và số còn lại
     * - qrToken: Token QR duy nhất
     * - validFrom/validTo: Khoảng hiệu lực
     * - state: Trạng thái (ACTIVE/USED/EXPIRED/VOID)
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "guest_id")
    private BookingGuest guest;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_service_id", nullable = false)
    private HotelService hotelService;

    @Column(nullable = false)
    private String unit;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal allowance = BigDecimal.ONE;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal remaining = BigDecimal.ONE;

    @Column(name = "qr_token", nullable = false, unique = true)
    private String qrToken;

    @Column(name = "valid_from")
    private LocalDateTime validFrom;

    @Column(name = "valid_to")
    private LocalDateTime validTo;

    @Column(nullable = false)
    private String state = "ACTIVE";

    // Check constraint: state in ('ACTIVE','USED','EXPIRED','VOID')
}
