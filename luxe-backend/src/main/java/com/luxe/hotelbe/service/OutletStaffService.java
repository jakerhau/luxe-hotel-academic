package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.LookupRoomRequest;
import com.luxe.hotelbe.dto.request.SellServiceRequest;
import com.luxe.hotelbe.dto.response.OutletLookupResponse;
import com.luxe.hotelbe.dto.response.OutletSaleResponse;

/**
 * OutletStaffService - Service interface for outlet staff operations
 * 
 * This service handles:
 * - Looking up guest information by room number or card code
 * - Selling services (restaurant, spa, laundry, etc.)
 * - Processing payments (cash/card or charge to room)
 */
public interface OutletStaffService {
    /**
     * Lookup guest information by room number or card code
     */
    OutletLookupResponse lookupRoom(LookupRoomRequest request);
    
    /**
     * Sell a service to guest
     */
    OutletSaleResponse sellService(SellServiceRequest request);
}

