package com.luxe.hotelbe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "payment_settings")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentSetting {
    /**
     * PaymentSetting: Cấu hình thanh toán cho khách sạn.
     * - hotelId/hotel: Khóa chính đồng thời là FK tới Hotel
     * - sepay*: Thông tin tích hợp cổng SEPAY
     */

    @Id
    @Column(name = "hotel_id")
    private Long hotelId;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "hotel_id")
    private Hotel hotel;

    @Column(name = "sepay_api_key")
    private String sepayApiKey;

    @Column(name = "sepay_secret")
    private String sepaySecret;

    @Column(name = "sepay_return_url")
    private String sepayReturnUrl;

    @Column(name = "sepay_webhook_secret")
    private String sepayWebhookSecret;
}
