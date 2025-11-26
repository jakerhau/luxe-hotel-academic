package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.constant.ErrorCode;
import com.luxe.hotelbe.dto.request.CreateInventoryRequest;
import com.luxe.hotelbe.dto.request.UpdateInventoryRequest;
import com.luxe.hotelbe.dto.response.InventoryResponse;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.Inventory;
import com.luxe.hotelbe.entity.RoomType;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.mapper.InventoryMapper;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.InventoryRepository;
import com.luxe.hotelbe.repository.RoomTypeRepository;
import com.luxe.hotelbe.service.InventoryService;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@RequiredArgsConstructor
public class InventoryServiceImp implements InventoryService {

    InventoryRepository inventoryRepository;
    InventoryMapper inventoryMapper;
    HotelRepository hotelRepository;
    RoomTypeRepository roomTypeRepository;

    @Override
    @Transactional(readOnly = true)
    public List<InventoryResponse> getAllInventoryByHotelId(Long hotelId) {
        validateHotelExists(hotelId);
        List<Inventory> inventories = inventoryRepository.findByHotelId(hotelId);
        return inventoryMapper.toInventoryResponseList(inventories);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<InventoryResponse> getInventoryByRoomType(Long hotelId, Long roomTypeId) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        List<Inventory> inventories = inventoryRepository.findByHotelIdAndRoomTypeId(hotelId, roomTypeId);
        return inventoryMapper.toInventoryResponseList(inventories);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<InventoryResponse> getInventoryByDateRange(Long hotelId, Long roomTypeId, LocalDate startDate, LocalDate endDate) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        validateDateRange(startDate, endDate);
        List<Inventory> inventories = inventoryRepository.findByHotelIdAndRoomTypeIdAndDateBetween(hotelId, roomTypeId, startDate, endDate);
        return inventoryMapper.toInventoryResponseList(inventories);
    }
    
    @Override
    @Transactional(readOnly = true)
    public InventoryResponse getInventoryById(Long hotelId, Long inventoryId) {
        validateHotelExists(hotelId);
        Inventory inventory = inventoryRepository.findByIdAndHotelId(inventoryId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.INVENTORY_NOT_FOUND));
        return inventoryMapper.toInventoryResponse(inventory);
    }
    
    @Override
    @Transactional(readOnly = true)
    public InventoryResponse getInventoryByDate(Long hotelId, Long roomTypeId, LocalDate date) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        Inventory inventory = inventoryRepository.findByHotelIdAndRoomTypeIdAndDate(hotelId, roomTypeId, date)
                .orElseThrow(() -> new AppException(ErrorCode.INVENTORY_NOT_FOUND));
        return inventoryMapper.toInventoryResponse(inventory);
    }

    @Override
    @Transactional
    public InventoryResponse addInventory(Long hotelId, CreateInventoryRequest request) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, request.getRoomTypeId());
        
        // Check if inventory already exists
        LocalDate date = LocalDate.parse(request.getDate());
        if (inventoryRepository.existsByHotelIdAndRoomTypeIdAndDate(hotelId, request.getRoomTypeId(), date)) {
            throw new AppException(ErrorCode.INVENTORY_ALREADY_EXISTS);
        }

        Hotel hotel = hotelRepository.findByIdAndIsActiveTrue(hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.HOTEL_NOT_FOUND));

        RoomType roomType = roomTypeRepository.findByIdAndHotelIdAndIsActiveTrue(request.getRoomTypeId(), hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND));

        Inventory inventory = inventoryMapper.toInventory(request, hotel, roomType);
        Inventory savedInventory = inventoryRepository.save(inventory);
        return inventoryMapper.toInventoryResponse(savedInventory);
    }

    @Override
    @Transactional
    public InventoryResponse updateInventory(Long hotelId, Long inventoryId, UpdateInventoryRequest request) {
        validateHotelExists(hotelId);
        Inventory inventory = inventoryRepository.findByIdAndHotelId(inventoryId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.INVENTORY_NOT_FOUND));
        inventoryMapper.updateInventoryFromRequest(request, inventory);
        Inventory updatedInventory = inventoryRepository.save(inventory);
        return inventoryMapper.toInventoryResponse(updatedInventory);
    }

    @Override
    @Transactional
    public void deleteInventory(Long hotelId, Long inventoryId) {
        validateHotelExists(hotelId);
        Inventory inventory = inventoryRepository.findByIdAndHotelId(inventoryId, hotelId)
                .orElseThrow(() -> new AppException(ErrorCode.INVENTORY_NOT_FOUND));
        inventoryRepository.delete(inventory);
    }
    
    @Override
    @Transactional
    public void deleteInventoryByDate(Long hotelId, Long roomTypeId, LocalDate date) {
        validateHotelExists(hotelId);
        validateRoomTypeExists(hotelId, roomTypeId);
        Inventory inventory = inventoryRepository.findByHotelIdAndRoomTypeIdAndDate(hotelId, roomTypeId, date)
                .orElseThrow(() -> new AppException(ErrorCode.INVENTORY_NOT_FOUND));
        inventoryRepository.delete(inventory);
    }
    
    @Override
    public boolean inventoryExists(Long hotelId, Long roomTypeId, LocalDate date) {
        return inventoryRepository.existsByHotelIdAndRoomTypeIdAndDate(hotelId, roomTypeId, date);
    }

    private void validateHotelExists(Long hotelId) {
        if (!hotelRepository.existsById(hotelId)) {
            throw new AppException(ErrorCode.HOTEL_NOT_FOUND);
        }
    }
    
    private void validateRoomTypeExists(Long hotelId, Long roomTypeId) {
        if (!roomTypeRepository.existsByIdAndHotelId(roomTypeId, hotelId)) {
            throw new AppException(ErrorCode.ROOM_TYPE_NOT_FOUND);
        }
    }
    
    private void validateDateRange(LocalDate startDate, LocalDate endDate) {
        if (startDate == null || endDate == null) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
        if (endDate.isBefore(startDate)) {
            throw new AppException(ErrorCode.INVALID_DATE_RANGE);
        }
    }
}
