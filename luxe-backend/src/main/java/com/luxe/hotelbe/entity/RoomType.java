package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "room_types",
       uniqueConstraints = @UniqueConstraint(columnNames = {"hotel_id", "code"}))
@Data
@NoArgsConstructor
@AllArgsConstructor
public class RoomType {
    /**
     * RoomType: Định nghĩa loại phòng và các thuộc tính hiển thị/giới hạn.
     * - id: Khóa chính tự tăng
     * - hotel: Khách sạn sở hữu loại phòng (FK)
     * - code: Mã loại phòng duy nhất trong 1 khách sạn
     * - name: Tên loại phòng (bắt buộc)
     * - capacity: Sức chứa tối đa (mặc định 2)
     * - description: Mô tả loại phòng
     * - amenities: Danh sách tiện ích (JSONB)
     * - is_active: Trạng thái hoạt động
     * - cover_image: Ảnh bìa
     * - gallery_images: Danh sách ảnh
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

    @Column(nullable = false)
    private Integer capacity = 2;

    @Column(name = "total_rooms", nullable = false)
    private Integer totalRooms = 10; // Default number of rooms of this type

    @Column(columnDefinition = "TEXT")
    private String description;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "amenities", columnDefinition = "jsonb")
    private List<String> amenities = new ArrayList<>();

    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;

    @Column(name = "cover_image")
    private String coverImage;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "gallery_images", columnDefinition = "jsonb")
    private List<String> galleryImages = new ArrayList<>();

    @PrePersist
    public void prePersist() {
        if (this.code == null || this.code.isBlank()){
            String uniquePart = System.currentTimeMillis() + "-" + (int)(Math.random() * 1000);
            this.code = "RT-" + uniquePart;
        }
    }
}
