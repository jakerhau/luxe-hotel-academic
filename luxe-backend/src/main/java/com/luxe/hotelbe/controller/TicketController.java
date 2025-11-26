package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.RedeemTicketRequest;
import com.luxe.hotelbe.dto.request.SellTicketRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.RedeemTicketResponse;
import com.luxe.hotelbe.dto.response.SellTicketResponse;
import com.luxe.hotelbe.service.TicketService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/pms/tickets")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class TicketController {
    
    TicketService ticketService;

    /**
     * Sell tickets for a service
     * Bán vé dịch vụ
     */
    @PostMapping("/sell")
    public ResponseEntity<ApiResponse<SellTicketResponse>> sellTickets(@Valid @RequestBody SellTicketRequest request) {
        SellTicketResponse response = ticketService.sellTickets(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(new ApiResponse<>(
                        HttpStatus.CREATED.value(),
                        "Tickets sold successfully",
                        response
                ));
    }

    /**
     * Redeem ticket by QR code
     * Xác nhận vé dịch vụ bằng mã QR
     */
    @PostMapping("/redeem")
    public ApiResponse<RedeemTicketResponse> redeemTicket(@Valid @RequestBody RedeemTicketRequest request) {
        return ApiResponse.<RedeemTicketResponse>builder()
                .result(ticketService.redeemTicket(request.getQrToken(), request.getLocation(), request.getNote()))
                .message("Ticket redeemed successfully")
                .status(200)
                .build();
    }
}
