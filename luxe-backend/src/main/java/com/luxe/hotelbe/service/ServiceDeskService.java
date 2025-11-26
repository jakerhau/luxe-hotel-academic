package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.request.AssignServiceRequestRequest;
import com.luxe.hotelbe.dto.request.CreateServiceRequestRequest;
import com.luxe.hotelbe.dto.request.UpdateServiceRequestStatusRequest;
import com.luxe.hotelbe.dto.response.ServiceRequestResponse;

import java.util.List;

/**
 * ServiceDeskService - Service interface for managing service requests
 * 
 * This service handles:
 * - Creating service requests from customers
 * - Assigning tasks to staff members
 * - Tracking request status
 * - Retrieving service requests
 */
public interface ServiceDeskService {
    /**
     * Create a new service request
     */
    ServiceRequestResponse createServiceRequest(CreateServiceRequestRequest request);
    
    /**
     * Assign a service request to a staff member
     */
    ServiceRequestResponse assignServiceRequest(Long requestId, AssignServiceRequestRequest request);
    
    /**
     * Update the status of a service request
     */
    ServiceRequestResponse updateServiceRequestStatus(Long requestId, UpdateServiceRequestStatusRequest request);
    
    /**
     * Get service request by ID
     */
    ServiceRequestResponse getServiceRequestById(Long requestId);
    
    /**
     * Get all service requests for a booking
     */
    List<ServiceRequestResponse> getServiceRequestsByBookingId(Long bookingId);
    
    /**
     * Get all open service requests
     */
    List<ServiceRequestResponse> getOpenServiceRequests();
    
    /**
     * Get all service requests assigned to a staff member
     */
    List<ServiceRequestResponse> getServiceRequestsByStaffId(Long staffId);
}

