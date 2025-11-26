package com.luxe.hotelbe.controller;

import com.luxe.hotelbe.dto.request.AssignServiceRequestRequest;
import com.luxe.hotelbe.dto.request.CreateServiceRequestRequest;
import com.luxe.hotelbe.dto.request.UpdateServiceRequestStatusRequest;
import com.luxe.hotelbe.dto.response.ApiResponse;
import com.luxe.hotelbe.dto.response.ServiceRequestResponse;
import com.luxe.hotelbe.service.ServiceDeskService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * ServiceDeskController - Controller for managing service requests
 * 
 * This controller handles:
 * - Creating service requests from customers
 * - Assigning tasks to staff members
 * - Tracking request status
 * - Retrieving service requests
 */
@RestController
@RequestMapping("/api/pms/service-desk")
@RequiredArgsConstructor
@FieldDefaults(level = lombok.AccessLevel.PRIVATE, makeFinal = true)
public class ServiceDeskController {

    ServiceDeskService serviceDeskService;

    /**
     * Tiếp nhận Yêu cầu: Tạo yêu cầu dịch vụ mới từ khách
     */
    @PostMapping("/requests")
    public ApiResponse<ServiceRequestResponse> createServiceRequest(@RequestBody CreateServiceRequestRequest request) {
        ServiceRequestResponse response = serviceDeskService.createServiceRequest(request);
        return ApiResponse.<ServiceRequestResponse>builder()
                .status(200)
                .message("Service request created successfully")
                .result(response)
                .build();
    }

    /**
     * Phân công: Gán yêu cầu cho nhân viên
     */
    @PostMapping("/requests/{requestId}/assign")
    public ApiResponse<ServiceRequestResponse> assignServiceRequest(
            @PathVariable Long requestId,
            @RequestBody AssignServiceRequestRequest request) {
        ServiceRequestResponse response = serviceDeskService.assignServiceRequest(requestId, request);
        return ApiResponse.<ServiceRequestResponse>builder()
                .status(200)
                .message("Service request assigned successfully")
                .result(response)
                .build();
    }

    /**
     * Theo dõi Trạng thái: Cập nhật trạng thái yêu cầu
     */
    @PatchMapping("/requests/{requestId}/status")
    public ApiResponse<ServiceRequestResponse> updateServiceRequestStatus(
            @PathVariable Long requestId,
            @RequestBody UpdateServiceRequestStatusRequest request) {
        ServiceRequestResponse response = serviceDeskService.updateServiceRequestStatus(requestId, request);
        return ApiResponse.<ServiceRequestResponse>builder()
                .status(200)
                .message("Service request status updated successfully")
                .result(response)
                .build();
    }

    /**
     * Lấy thông tin yêu cầu theo ID
     */
    @GetMapping("/requests/{requestId}")
    public ApiResponse<ServiceRequestResponse> getServiceRequestById(@PathVariable Long requestId) {
        ServiceRequestResponse response = serviceDeskService.getServiceRequestById(requestId);
        return ApiResponse.<ServiceRequestResponse>builder()
                .status(200)
                .message("Service request found")
                .result(response)
                .build();
    }

    /**
     * Lấy danh sách yêu cầu theo booking ID
     */
    @GetMapping("/requests/booking/{bookingId}")
    public ApiResponse<List<ServiceRequestResponse>> getServiceRequestsByBookingId(@PathVariable Long bookingId) {
        List<ServiceRequestResponse> responses = serviceDeskService.getServiceRequestsByBookingId(bookingId);
        return ApiResponse.<List<ServiceRequestResponse>>builder()
                .status(200)
                .message("Service requests found")
                .result(responses)
                .build();
    }

    /**
     * Lấy danh sách yêu cầu chưa được phân công
     */
    @GetMapping("/requests/open")
    public ApiResponse<List<ServiceRequestResponse>> getOpenServiceRequests() {
        List<ServiceRequestResponse> responses = serviceDeskService.getOpenServiceRequests();
        return ApiResponse.<List<ServiceRequestResponse>>builder()
                .status(200)
                .message("Open service requests found")
                .result(responses)
                .build();
    }

    /**
     * Lấy danh sách yêu cầu theo staff ID
     */
    @GetMapping("/requests/staff/{staffId}")
    public ApiResponse<List<ServiceRequestResponse>> getServiceRequestsByStaffId(@PathVariable Long staffId) {
        List<ServiceRequestResponse> responses = serviceDeskService.getServiceRequestsByStaffId(staffId);
        return ApiResponse.<List<ServiceRequestResponse>>builder()
                .status(200)
                .message("Service requests found")
                .result(responses)
                .build();
    }
}
