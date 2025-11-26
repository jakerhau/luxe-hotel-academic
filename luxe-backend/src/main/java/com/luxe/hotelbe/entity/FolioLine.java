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

@Entity
@Table(name = "folio_lines")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class FolioLine {
    /**
     * FolioLine: Dòng thu/chi trong sổ Folio.
     * - id: Khóa chính tự tăng
     * - folio: Sổ liên quan (FK)
     * - lineType: Loại dòng (CHARGE/PAYMENT/ADJUSTMENT...)
     * - date: Ngày ghi nhận
     * - description: Mô tả
     * - qty/unitPrice/amount: Số lượng, đơn giá, thành tiền
     * - taxJson: Cấu trúc thuế dạng JSON
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "folio_id", nullable = false)
    private Folio folio;

    @Column(name = "line_type", nullable = false)
    private String lineType;

    private LocalDate date;

    private String description;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal qty = BigDecimal.ONE;

    @Column(name = "unit_price", nullable = false, precision = 14, scale = 2)
    private BigDecimal unitPrice = BigDecimal.ZERO;

    @Column(nullable = false, precision = 14, scale = 2)
    private BigDecimal amount;

    @Column(name = "tax_json", nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    @ColumnDefault("'{}'::jsonb")
    private String taxJson = "{}";
}
