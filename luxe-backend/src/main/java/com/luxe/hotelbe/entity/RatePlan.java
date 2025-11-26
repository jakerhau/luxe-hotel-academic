package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.ColumnDefault;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

@Entity
@Table(name = "rate_plans",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "code"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class RatePlan {
    /**
     * RatePlan: Gói giá áp dụng cho loại phòng trong từng ngày.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn (FK)
     * - code: Mã gói giá duy nhất trong 1 khách sạn
     * - name: Tên gói giá
     * - policyJson: Chính sách (hủy/đổi/điều kiện) dạng JSON
     */

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hotel_id", nullable = false)
    private Hotel hotel;

    @Column(nullable = false)
    private String code;

    @Column(nullable = false)
    private String name;

    @Column(name = "policy_json", nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    @ColumnDefault("'{}'::jsonb")
    private String policyJson = "{}";

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
}
