package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.dto.request.HoldRequest;
import com.luxe.hotelbe.dto.response.HoldResponse;
import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.mapper.HoldMapper;
import com.luxe.hotelbe.mapper.InventoryLedgerMapper;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.HoldService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class HoldServiceImp implements HoldService {

    HotelRepository hotelRepository;
    RoomTypeRepository roomTypeRepository;
    RatePlanRepository ratePlanRepository;
    InventoryRepository inventoryRepository;
    InventoryLedgerRepository inventoryLedgerRepository;
    HoldRepository holdRepository;
    HotelServiceRepository hotelServiceRepository;

    InventoryLedgerMapper inventoryLedgerMapper;


    HoldMapper holdMapper;

    @Override
    @Transactional
    public HoldResponse holdRoom(Long hotelId, HoldRequest request) {
        // Validate Hotel, RoomType, RatePlan
        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));

        RoomType roomType = roomTypeRepository.findByIdAndHotelIdAndIsActiveTrue(request.getRoomTypeId(), hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));

        RatePlan ratePlan = ratePlanRepository.findByHotelIdAndIdAndIsActiveTrue(hotelId, request.getRatePlanId())
                .orElseThrow(() -> new AppException(ErrorCode.RATE_PLAN_NOT_FOUND));

        // Validate HotelService if provided
        HotelService hotelService = null;
        if (request.getPackageId() != null) {
            hotelService = hotelServiceRepository.findByIdAndHotelIdAndIsActiveTrue(request.getPackageId(), hotelId)
                    .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND)); // Or create specific error code for hotel service
        }

        LocalDate checkinDate = LocalDate.parse(request.getCheckinDate());
        LocalDate checkoutDate = LocalDate.parse(request.getCheckoutDate());

        // Validate dates
        if (checkoutDate.isBefore(checkinDate) || checkoutDate.isEqual(checkinDate)) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }

        // Store in final variables for lambda usage
        final Hotel finalHotel = hotel;
        final RoomType finalRoomType = roomType;

        // Kiểm tra Inventory
        // Check inventory for each day - auto-create if not exists
        for (LocalDate date = checkinDate; date.isBefore(checkoutDate); date = date.plusDays(1)) {
            final LocalDate finalDate = date; // Final copy for lambda usage
            
            Inventory inventory = inventoryRepository.findByHotelIdAndRoomTypeIdAndDate(hotelId, request.getRoomTypeId(), finalDate)
                    .orElseGet(() -> {
                        // Auto-create inventory if not exists with full allotment from RoomType
                        log.info("Auto-creating inventory for hotel={}, roomType={}, date={}", hotelId, request.getRoomTypeId(), finalDate);
                        Inventory newInventory = new Inventory();
                        newInventory.setHotel(finalHotel);
                        newInventory.setRoomType(finalRoomType);
                        newInventory.setDate(finalDate);
                        newInventory.setAllotment(finalRoomType.getTotalRooms());
                        return inventoryRepository.save(newInventory);
                    });

            // Check if there are enough rooms available
            if (inventory.getAllotment() < request.getQty()) {
                throw new AppException(ErrorCode.INSUFFICIENT_INVENTORY);
            }

            // Check for existing holds that might reduce availability
            List<Hold> existingHolds = holdRepository.findActiveHoldsForRoomTypeAndDateRange(
                    hotelId, request.getRoomTypeId(), finalDate, finalDate, LocalDateTime.now());
            
            int heldRooms = existingHolds.stream()
                    .mapToInt(Hold::getQty)
                    .sum();

            if (inventory.getAllotment() - heldRooms < request.getQty()) {
                throw new AppException(ErrorCode.INSUFFICIENT_INVENTORY);
            }
        }

        // Bước 1: INSERT một bản ghi mới vào bảng holds với state = 'ACTIVE'
        Hold hold = holdMapper.toHold(request, hotel, roomType, ratePlan, hotelService);

        Hold savedHold = holdRepository.save(hold);

        // Bước 2: INSERT inventory_ledger với hold_delta = +1 và hold_id
        for (LocalDate date = checkinDate; date.isBefore(checkoutDate); date = date.plusDays(1)) {
            Hotel hotelToAdd = hotelRepository.findById(hotelId).orElseThrow();
            RoomType roomTypeToAdd = roomTypeRepository.findById(request.getRoomTypeId()).orElseThrow();

            InventoryLedger ledgerEntry = inventoryLedgerMapper.createInventoryLedgerEntry(
                    request.getQty(), date, hotelToAdd, roomTypeToAdd, savedHold);

            inventoryLedgerRepository.save(ledgerEntry);
        }

        // Trả về token + thời gian hết hạn
        return holdMapper.toHoldResponse(savedHold);
    }

    @Override
    @Transactional(readOnly = true)
    public HoldResponse getHoldByToken(String token) {
        Hold hold = holdRepository.findByToken(token)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        
        // Check if hold is still valid (not expired)
        if (hold.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new AppException(ErrorCode.NOT_FOUND);
        }
        
        return holdMapper.toHoldResponse(hold);
    }

    @Override
    @Transactional
    public void releaseHold(String token) {
        Hold hold = holdRepository.findByToken(token)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        
        // Xóa các inventory_ledger entries liên quan đến hold này
        LocalDate checkinDate = hold.getCheckinDate();
        LocalDate checkoutDate = hold.getCheckoutDate();
        
        for (LocalDate date = checkinDate; date.isBefore(checkoutDate); date = date.plusDays(1)) {
            inventoryLedgerRepository.deleteByHoldId(hold.getId());
        }
        
        holdRepository.delete(hold);
    }



    @Override
    @Transactional(readOnly = true)
    public boolean isHoldValid(String token) {
        try {
            Hold hold = holdRepository.findByToken(token)
                    .orElse(null);
            
            if (hold == null) {
                return false;
            }
            
            return hold.getExpiresAt().isAfter(LocalDateTime.now());
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Clean up expired holds every 2 minutes
     * Dọn dẹp các hold đã hết hạn mỗi 2 phút
     */
    @Scheduled(fixedRate = 120000) // 2 minutes
    @Transactional
    public void cleanupExpiredHolds() {
        LocalDateTime now = LocalDateTime.now();
        List<Hold> expiredHolds = holdRepository.findExpiredHolds(now);
        
        if (!expiredHolds.isEmpty()) {
            log.info("Cleaning up {} expired holds", expiredHolds.size());
            for (Hold expiredHold : expiredHolds) {
                try {
                    // Xóa ledger để hoàn lại inventory trước khi xóa hold
                    inventoryLedgerRepository.deleteByHoldId(expiredHold.getId());
                    
                    // Đặt hold_id = null cho tất cả bookings liên quan trước khi xóa hold
                    // (Prevent foreign key constraint violation)
                    holdRepository.clearBookingReferences(expiredHold.getId());
                    
                    // Xóa hold
                    holdRepository.deleteById(expiredHold.getId());
                    log.debug("Successfully deleted expired hold id={}", expiredHold.getId());
                } catch (Exception e) {
                    log.error("Error cleaning up hold id={}: {}", expiredHold.getId(), e.getMessage());
                }
            }
            log.info("Successfully cleaned up expired holds");
        }
    }
}