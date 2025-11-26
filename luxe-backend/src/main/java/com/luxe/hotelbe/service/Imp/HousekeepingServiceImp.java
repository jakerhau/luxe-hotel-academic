package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.request.UpdateRoomHousekeepingStatusRequest;
import com.luxe.hotelbe.dto.request.ReportMaintenanceRequest;
import com.luxe.hotelbe.dto.response.RoomHousekeepingStatusResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.*;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.constant.State;
import com.luxe.hotelbe.exception.AppException;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * HousekeepingServiceImp - Service implementation for housekeeping management
 * 
 * This service handles:
 * - Getting list of rooms needing cleaning/inspection
 * - Updating room housekeeping status
 * - Reporting maintenance issues
 * 
 * Note: Uses existing services (RoomService, BookingRoomService, BookingService)
 * instead of creating new repositories
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class HousekeepingServiceImp implements HousekeepingService {

    RoomRepository roomRepository;
    BookingRoomService bookingRoomService;

    @Override
    @Transactional(readOnly = true)
    public List<RoomHousekeepingStatusResponse> getRoomsNeedingCleaning(Long hotelId) {
        // Lấy các phòng DIRTY cần dọn dẹp
        List<Room> dirtyRooms = roomRepository.findByHotelIdAndState(hotelId, State.DIRTY);
        
        return dirtyRooms.stream()
                .map(this::mapRoomToHousekeepingStatus)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<RoomHousekeepingStatusResponse> getRoomsNeedingInspection(Long hotelId) {
        // Phòng cần inspection là các phòng CLEAN cần kiểm tra chất lượng
        List<Room> cleanRooms = roomRepository.findByHotelIdAndState(hotelId, State.CLEAN);
        
        return cleanRooms.stream()
                .map(this::mapRoomToHousekeepingStatus)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public RoomHousekeepingStatusResponse updateRoomHousekeepingStatus(
            Long hotelId, UpdateRoomHousekeepingStatusRequest request) {
        
        Room room = roomRepository.findByIdAndHotelId(request.getRoomId(), hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Cập nhật trạng thái phòng dựa trên housekeeping status
        String newStatus = request.getNewStatus();
        if ("CLEAN".equals(newStatus)) {
            // Sau khi dọn xong, phòng thành CLEAN
            bookingRoomService.updateRoomState(room, "CLEAN");
        } else if ("INSPECTED".equals(newStatus)) {
            // Sau khi kiểm tra xong, phòng thành AVAILABLE (sẵn sàng cho khách)
            bookingRoomService.updateRoomState(room, "AVAILABLE");
        } else if ("OOO".equals(newStatus) || "OOS".equals(newStatus)) {
            // Nếu cần bảo trì, chuyển sang OOO hoặc OOS
            State targetState = "OOO".equals(newStatus) ? State.OOO : State.OOS;
            bookingRoomService.updateRoomState(room, targetState.name());
        }
        
        log.info("Housekeeping status updated for room {} to {}", room.getNumber(), newStatus);
        
        return mapRoomToHousekeepingStatus(room);
    }

    @Override
    @Transactional
    public RoomHousekeepingStatusResponse reportMaintenanceIssue(
            Long hotelId, ReportMaintenanceRequest request) {
        
        Room room = roomRepository.findByIdAndHotelId(request.getRoomId(), hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Chuyển phòng sang OOO hoặc OOS dựa trên priority
        String priority = request.getPriority();
        if ("URGENT".equals(priority) || "HIGH".equals(priority)) {
            // Vấn đề nghiêm trọng -> OOS (không thể sử dụng)
            bookingRoomService.updateRoomState(room, "OOS");
        } else {
            // Vấn đề bình thường -> OOO (đang bảo trì nhưng có thể dùng sau)
            bookingRoomService.updateRoomState(room, "OOO");
        }
        
        log.info("Maintenance issue reported for room {}: {} - Priority: {}", 
                room.getNumber(), request.getIssueDescription(), priority);
        
        return mapRoomToHousekeepingStatus(room);
    }

    /**
     * Map Room to RoomHousekeepingStatusResponse
     */
    private RoomHousekeepingStatusResponse mapRoomToHousekeepingStatus(Room room) {
        return RoomHousekeepingStatusResponse.builder()
                .roomId(room.getId())
                .roomNumber(room.getNumber())
                .currentStatus(room.getState().name())
                .needsCleaning(room.getState() == State.DIRTY)
                .needsInspection(room.getState() == State.CLEAN)
                .hotelId(room.getHotel().getId())
                .build();
    }
}

