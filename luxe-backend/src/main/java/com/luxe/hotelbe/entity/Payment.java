package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "payments")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Payment {
    /**
     * Payment: Giao dịch thanh toán cho một booking/folio.
     * - id: Khóa chính tự tăng
     * - booking: Đơn đặt phòng liên quan (FK)
     * - folio: Sổ thu/chi liên quan (FK, tùy chọn)
     * - provider: Nhà cung cấp thanh toán (VD: SEPAY)
     * - status: Trạng thái giao dịch
     * - amount/currency: Số tiền và tiền tệ
     * - externalId: Mã tham chiếu từ cổng thanh toán
     * - idempotencyKey: Khóa chống trùng lặp giao dịch
     * - metadata: Dữ liệu kèm theo dạng JSON
     * - createdAt: Thời điểm tạo bản ghi
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = true)
    private Booking booking = null;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "folio_id", nullable = true)
    private Folio folio = null;

    @Column(nullable = false)
    private String provider = "VNPAY";

    @Column(nullable = false)
    private String status;

    @Column(nullable = false)
    private String currency = "VND";

    // ====== Thông tin đặc thù của VNPAY ======

    /** Mã giao dịch TransactionNo */
    @Column(name = "transaction_no", length = 100)
    private String transactionNo;

    /** So hóa đơn TxnRef */
    @Column(name = "invoice_no", length = 100)
    private String invoiceNo;

    /** Số tiền thanh toán */
    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal amount;

    /** Nội dung thanh toán */
    @Column(name = "order_info", length = 255)
    private String orderInfo;

    /** Mã ngân hàng BankCode */
    @Column(name = "bank_code", length = 50)
    private String bankCode;

    /** Mã CardType */
    @Column(name = "card_type", length = 50)
    private String cardType;

    @Column(nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    @ColumnDefault("'{}'::jsonb")
    private String metadata = "{}";

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }

    // Check constraint: status in ('PENDING','AUTHORIZED','CAPTURED','FAILED','REFUNDED','VOID')
}
