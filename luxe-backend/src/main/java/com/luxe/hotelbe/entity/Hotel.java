package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Hotel: Thực thể khách sạn chứa thông tin cấu hình và mô tả chung.
 * - id: Khóa chính tự tăng
 * - name: Tên khách sạn (bắt buộc)
 * - city: Thành phố (bắt buộc)
 * - timezone: Múi giờ của khách sạn (VD: Asia/Ho_Chi_Minh)
 * - currency: Mã tiền tệ (VD: VND, USD)
 * - taxConfigJson: Cấu hình thuế dạng JSON (thuế VAT, dịch vụ...)
 * - hotelDescription: Mô tả chi tiết về khách sạn
 * - amenities: Danh sách tiện ích (JSONB)
 * - coverImage: Ảnh bìa đại diện
 * - galleryImages: Bộ sưu tập ảnh (JSONB)
 * - status: Trạng thái hoạt động của khách sạn
 */

@Entity
@Table(name = "hotels")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Hotel {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String city;

    @Column(columnDefinition = "TEXT")
    private String address;

    @Column(name = "contact_phone")
    private String contactPhone;

    @Column(name = "contact_email")
    private String contactEmail;

    private String timezone;

    private String currency;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "tax_config_json")
    private Map<String, Object> taxConfigJson = new HashMap<>();


    @Column(columnDefinition = "TEXT")
    private String hotelDescription;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "amenities", columnDefinition = "jsonb")
    private List<String> amenities = new ArrayList<>();

    @Column(name = "cover_image")
    private String coverImage;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "gallery_images", columnDefinition = "jsonb")
    private List<String> galleryImages = new ArrayList<>();

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
}