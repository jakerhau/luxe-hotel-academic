package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.constant.ServiceRequestState;
import com.luxe.hotelbe.dto.request.AssignServiceRequestRequest;
import com.luxe.hotelbe.dto.request.CreateServiceRequestRequest;
import com.luxe.hotelbe.dto.request.UpdateServiceRequestStatusRequest;
import com.luxe.hotelbe.dto.response.ServiceRequestAssignmentResponse;
import com.luxe.hotelbe.dto.response.ServiceRequestResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.ServiceDeskService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * ServiceDeskServiceImp - Service implementation for managing service requests
 * 
 * This service handles:
 * - Creating service requests from customers
 * - Assigning tasks to staff members
 * - Tracking request status
 * - Retrieving service requests
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class ServiceDeskServiceImp implements ServiceDeskService {

    ServiceRequestRepository serviceRequestRepository;
    ServiceRequestAssignmentRepository serviceRequestAssignmentRepository;
    BookingRepository bookingRepository;
    UserRepository userRepository;

    @Override
    @Transactional
    public ServiceRequestResponse createServiceRequest(CreateServiceRequestRequest request) {
        // Validate booking exists
        Booking booking = bookingRepository.findById(request.getBookingId())
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        // Create service request
        ServiceRequest serviceRequest = new ServiceRequest();
        serviceRequest.setBooking(booking);
        serviceRequest.setCategory(request.getCategory());
        serviceRequest.setCustomerNote(request.getCustomerNote());
        serviceRequest.setState(ServiceRequestState.OPEN.name());

        serviceRequestRepository.save(serviceRequest);

        log.info("Created service request {} for booking {}", serviceRequest.getId(), booking.getCode());

        return mapToResponse(serviceRequest);
    }

    @Override
    @Transactional
    public ServiceRequestResponse assignServiceRequest(Long requestId, AssignServiceRequestRequest request) {
        // Get service request
        ServiceRequest serviceRequest = serviceRequestRepository.findById(requestId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Validate staff user exists
        User staffUser = userRepository.findById(request.getStaffUserId())
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Validate request is OPEN
        if (!ServiceRequestState.OPEN.name().equals(serviceRequest.getState())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Check if already assigned
        ServiceRequestAssignment existingAssignment = serviceRequestAssignmentRepository
                .findByServiceRequestIdAndStaffUserId(requestId, request.getStaffUserId())
                .orElse(null);

        if (existingAssignment != null) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Create assignment
        ServiceRequestAssignment assignment = new ServiceRequestAssignment();
        assignment.setServiceRequest(serviceRequest);
        assignment.setStaffUser(staffUser);
        assignment.setPriority(request.getPriority());

        // Calculate SLA due time if provided
        if (request.getSlaHours() != null && request.getSlaHours() > 0) {
            assignment.setSlaDueAt(LocalDateTime.now().plusHours(request.getSlaHours()));
        }

        serviceRequestAssignmentRepository.save(assignment);

        // Update service request state to IN_PROGRESS
        serviceRequest.setState(ServiceRequestState.IN_PROGRESS.name());
        serviceRequestRepository.save(serviceRequest);

        log.info("Assigned service request {} to staff user {}", requestId, staffUser.getId());

        return mapToResponse(serviceRequest);
    }

    @Override
    @Transactional
    public ServiceRequestResponse updateServiceRequestStatus(Long requestId, UpdateServiceRequestStatusRequest request) {
        // Get service request
        ServiceRequest serviceRequest = serviceRequestRepository.findById(requestId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Validate state
        try {
            ServiceRequestState.valueOf(request.getState());
        } catch (IllegalArgumentException e) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Update state
        serviceRequest.setState(request.getState());
        serviceRequestRepository.save(serviceRequest);

        // If resolved, update assignment
        if (ServiceRequestState.RESOLVED.name().equals(request.getState())) {
            List<ServiceRequestAssignment> assignments = serviceRequestAssignmentRepository
                    .findByServiceRequestId(requestId);
            
            for (ServiceRequestAssignment assignment : assignments) {
                if (assignment.getResolvedAt() == null) {
                    assignment.setResolvedAt(LocalDateTime.now());
                    serviceRequestAssignmentRepository.save(assignment);
                }
            }
        }

        log.info("Updated service request {} status to {}", requestId, request.getState());

        return mapToResponse(serviceRequest);
    }

    @Override
    public ServiceRequestResponse getServiceRequestById(Long requestId) {
        ServiceRequest serviceRequest = serviceRequestRepository.findById(requestId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        return mapToResponse(serviceRequest);
    }

    @Override
    public List<ServiceRequestResponse> getServiceRequestsByBookingId(Long bookingId) {
        List<ServiceRequest> requests = serviceRequestRepository.findByBookingId(bookingId);
        return requests.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    @Override
    public List<ServiceRequestResponse> getOpenServiceRequests() {
        List<ServiceRequest> requests = serviceRequestRepository.findByState(ServiceRequestState.OPEN.name());
        return requests.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    @Override
    public List<ServiceRequestResponse> getServiceRequestsByStaffId(Long staffId) {
        List<ServiceRequestAssignment> assignments = serviceRequestAssignmentRepository
                .findByStaffUserId(staffId);
        
        return assignments.stream()
                .map(assignment -> mapToResponse(assignment.getServiceRequest()))
                .collect(Collectors.toList());
    }

    /**
     * Map ServiceRequest entity to ServiceRequestResponse DTO
     */
    private ServiceRequestResponse mapToResponse(ServiceRequest serviceRequest) {
        ServiceRequestResponse.ServiceRequestResponseBuilder builder = ServiceRequestResponse.builder()
                .id(serviceRequest.getId())
                .bookingId(serviceRequest.getBooking().getId())
                .bookingCode(serviceRequest.getBooking().getCode())
                .customerNote(serviceRequest.getCustomerNote())
                .category(serviceRequest.getCategory())
                .state(serviceRequest.getState())
                .createdAt(serviceRequest.getCreatedAt())
                .updatedAt(serviceRequest.getUpdatedAt());

        // Add assignment if exists
        List<ServiceRequestAssignment> assignments = serviceRequestAssignmentRepository
                .findByServiceRequestId(serviceRequest.getId());
        
        if (!assignments.isEmpty()) {
            ServiceRequestAssignment assignment = assignments.get(0); // Get first assignment
            ServiceRequestAssignmentResponse assignmentResponse = ServiceRequestAssignmentResponse.builder()
                    .id(assignment.getId())
                    .staffUserId(assignment.getStaffUser().getId())
                    .staffName(assignment.getStaffUser().getEmail()) // Using email as name for now
                    .priority(assignment.getPriority())
                    .assignedAt(assignment.getAssignedAt())
                    .resolvedAt(assignment.getResolvedAt())
                    .slaDueAt(assignment.getSlaDueAt())
                    .build();
            builder.assignment(assignmentResponse);
        }

        return builder.build();
    }
}

