package com.luxe.hotelbe.controller;

import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;

import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import com.luxe.hotelbe.dto.request.AssignCardRequest;
import com.luxe.hotelbe.service.CardService;

@RestController
@RequestMapping("/api/pms")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class KeyCardController {

    CardService cardService;

    /**
     * Gán một thẻ từ cụ thể cho một lượt lưu trú của khách.
     */
    @PostMapping("/room-stays/{stayId}/assign-card")
    public void assignCard(@PathVariable Long stayId, @RequestBody AssignCardRequest request) {
        cardService.assignCardToStay(stayId, request.getCardNumber());
    }

    /**
     * Xóa bỏ việc gán thẻ (khi khách trả phòng hoặc báo mất)
     */    
    @DeleteMapping("/card-assignments/{assignmentId}")
    public void deleteCardAssignment() {
        // TODO: Implement delete card assignment
    }
}
