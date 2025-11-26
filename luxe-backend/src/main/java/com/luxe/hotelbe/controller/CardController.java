package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.request.CardSetupRequest;
import com.luxe.hotelbe.dto.request.CardUpdateRequest;
import com.luxe.hotelbe.dto.response.CardResponse;
import com.luxe.hotelbe.entity.Card;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.repository.CardRepository;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.constant.ErrorCode;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/pms/cards")
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class CardController {

    CardRepository cardRepository;
    HotelRepository hotelRepository;

    /**
     * GET /pms/cards/by-code?hotelId={hotelId}&cardCode={cardCode}
     * Tìm card theo mã card_code
     */
    @GetMapping("/by-code")
    public ResponseEntity<ApiResponse<CardResponse>> getCardByCode(
            @RequestParam Long hotelId,
            @RequestParam String cardCode) {
        
        Card card = cardRepository.findByHotelIdAndCardCode(hotelId, cardCode)
                .orElse(null);
        
        if (card == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(new ApiResponse<>(
                            HttpStatus.NOT_FOUND.value(),
                            "Card not found",
                            null
                    ));
        }

        CardResponse response = CardResponse.builder()
                .id(card.getId())
                .cardCode(card.getCardCode())
                .entryCode(card.getEntryCode())
                .state(card.getState())
                .expired(card.getExpired())
                .note(card.getNote())
                .build();

        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Card found",
                response
        ));
    }

    /**
     * POST /pms/cards/setup
     * Tạo card mới với card_code và entry_code
     */
    @PostMapping("/setup")
    public ResponseEntity<ApiResponse<CardResponse>> setupCard(@RequestBody CardSetupRequest request) {
        log.info("Setting up card: {}", request.getCardCode());

        Hotel hotel = hotelRepository.findById(request.getHotelId())
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Check if card already exists
        cardRepository.findByHotelIdAndCardCode(request.getHotelId(), request.getCardCode())
                .ifPresent(c -> {
                    throw new AppException(ErrorCode.BAD_REQUEST);
                });

        Card card = new Card();
        card.setHotel(hotel);
        card.setCardCode(request.getCardCode());
        card.setEntryCode(request.getEntryCode());
        card.setState("ACTIVE");
        card.setCreatedAt(LocalDateTime.now());
        card.setNote("Created during check-in");

        Card saved = cardRepository.save(card);

        CardResponse response = CardResponse.builder()
                .id(saved.getId())
                .cardCode(saved.getCardCode())
                .entryCode(saved.getEntryCode())
                .state(saved.getState())
                .expired(saved.getExpired())
                .note(saved.getNote())
                .build();

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(new ApiResponse<>(
                        HttpStatus.CREATED.value(),
                        "Card created successfully",
                        response
                ));
    }

    /**
     * PATCH /pms/cards/{cardId}/entry-code
     * Cập nhật entry_code cho card đã tồn tại
     */
    @PatchMapping("/{cardId}/entry-code")
    public ResponseEntity<ApiResponse<CardResponse>> updateCardEntryCode(
            @PathVariable Long cardId,
            @RequestBody CardUpdateRequest request) {
        
        log.info("Updating entry code for card ID: {}", cardId);

        Card card = cardRepository.findById(cardId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        card.setEntryCode(request.getEntryCode());
        card.setState("ACTIVE");
        card.setUpdatedAt(LocalDateTime.now());

        Card updated = cardRepository.save(card);

        CardResponse response = CardResponse.builder()
                .id(updated.getId())
                .cardCode(updated.getCardCode())
                .entryCode(updated.getEntryCode())
                .state(updated.getState())
                .expired(updated.getExpired())
                .note(updated.getNote())
                .build();

        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Card entry code updated successfully",
                response
        ));
    }

    /**
     * POST /pms/cards/{cardId}/revoke
     * Revoke (vô hiệu hóa) một card
     */
    @PostMapping("/{cardId}/revoke")
    public ResponseEntity<ApiResponse<CardResponse>> revokeCard(@PathVariable Long cardId) {
        log.info("Revoking card ID: {}", cardId);

        Card card = cardRepository.findById(cardId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        card.setState("REVOKED");
        card.setEntryCode(null); // Clear entry code
        card.setExpired(LocalDateTime.now());
        card.setUpdatedAt(LocalDateTime.now());
        card.setNote((card.getNote() != null ? card.getNote() + " | " : "") + "Revoked at " + LocalDateTime.now());

        Card revoked = cardRepository.save(card);

        CardResponse response = CardResponse.builder()
                .id(revoked.getId())
                .cardCode(revoked.getCardCode())
                .entryCode(revoked.getEntryCode())
                .state(revoked.getState())
                .expired(revoked.getExpired())
                .note(revoked.getNote())
                .build();

        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Card revoked successfully",
                response
        ));
    }

    /**
     * GET /pms/cards/by-entry-code?hotelId={hotelId}&entryCode={entryCode}
     * Tìm tất cả cards có entry_code cụ thể (để hiển thị trong room info)
     */
    @GetMapping("/by-entry-code")
    public ResponseEntity<ApiResponse<java.util.List<CardResponse>>> getCardsByEntryCode(
            @RequestParam Long hotelId,
            @RequestParam String entryCode) {
        
        java.util.List<Card> cards = cardRepository.findByHotelIdAndEntryCode(hotelId, entryCode);

        java.util.List<CardResponse> responses = cards.stream()
                .map(card -> CardResponse.builder()
                        .id(card.getId())
                        .cardCode(card.getCardCode())
                        .entryCode(card.getEntryCode())
                        .state(card.getState())
                        .expired(card.getExpired())
                        .note(card.getNote())
                        .build())
                .collect(java.util.stream.Collectors.toList());

        return ResponseEntity.ok(new ApiResponse<>(
                HttpStatus.OK.value(),
                "Cards found",
                responses
        ));
    }
}
