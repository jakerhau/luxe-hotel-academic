package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.SellTicketRequest;
import com.luxe.hotelbe.dto.response.RedeemTicketResponse;
import com.luxe.hotelbe.dto.response.SellTicketResponse;

public interface TicketService {
    SellTicketResponse sellTickets(SellTicketRequest request);
    RedeemTicketResponse redeemTicket(String qrToken, String location, String note);
}


