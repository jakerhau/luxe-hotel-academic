package com.luxe.hotelbe.service;

import com.luxe.hotelbe.dto.CreateHotelServiceDto;
import com.luxe.hotelbe.dto.HotelServiceDto;
import com.luxe.hotelbe.dto.UpdateHotelServiceDto;
import com.luxe.hotelbe.entity.Hotel;
import com.luxe.hotelbe.entity.HotelService;
import com.luxe.hotelbe.exception.ResourceNotFoundException;
import com.luxe.hotelbe.repository.HotelRepository;
import com.luxe.hotelbe.repository.HotelServiceRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class HotelServiceService {
    
    private final HotelServiceRepository hotelServiceRepository;
    private final HotelRepository hotelRepository;
    
    /**
     * Get all active services for a hotel
     */
    @Transactional(readOnly = true)
    public List<HotelServiceDto> getAllServicesByHotelId(Long hotelId) {
        return hotelServiceRepository.findByHotelIdAndIsActiveTrue(hotelId)
                .stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }
    
    /**
     * Get service by ID
     */
    @Transactional(readOnly = true)
    public HotelServiceDto getServiceById(Long id) {
        HotelService service = hotelServiceRepository.findById(id)
                .filter(HotelService::getIsActive)
                .orElseThrow(() -> new ResourceNotFoundException("Hotel service not found with id: " + id));
        return convertToDto(service);
    }
    
    /**
     * Get service by ID and hotel ID
     */
    @Transactional(readOnly = true)
    public HotelServiceDto getServiceByIdAndHotelId(Long id, Long hotelId) {
        HotelService service = hotelServiceRepository.findByIdAndHotelIdAndIsActiveTrue(id, hotelId)
                .orElseThrow(() -> new ResourceNotFoundException("Hotel service not found with id: " + id + " for hotel: " + hotelId));
        return convertToDto(service);
    }
    
    /**
     * Create new service
     */
    @Transactional
    public HotelServiceDto createService(CreateHotelServiceDto dto) {
        // Validate hotel exists
        Hotel hotel = hotelRepository.findById(dto.getHotelId())
                .orElseThrow(() -> new ResourceNotFoundException("Hotel not found with id: " + dto.getHotelId()));
        
        HotelService service = new HotelService();
        service.setHotel(hotel);
        service.setName(dto.getName());
        service.setDescription(dto.getDescription());
        service.setCoverImage(dto.getCoverImage());
        service.setStatus(dto.getStatus() != null ? dto.getStatus() : "AVAILABLE");
        service.setPrice(dto.getPrice());
        service.setPricingModel(dto.getPricingModel() != null ? dto.getPricingModel() : "PER_PERSON");
        service.setMaxCapacity(dto.getMaxCapacity());
        service.setBookingDiscount(dto.getBookingDiscount() != null ? dto.getBookingDiscount() : java.math.BigDecimal.ZERO);
        service.setIsActive(true);
        
        HotelService saved = hotelServiceRepository.save(service);
        return convertToDto(saved);
    }
    
    /**
     * Update existing service
     */
    @Transactional
    public HotelServiceDto updateService(Long id, UpdateHotelServiceDto dto) {
        HotelService service = hotelServiceRepository.findById(id)
                .filter(HotelService::getIsActive)
                .orElseThrow(() -> new ResourceNotFoundException("Hotel service not found with id: " + id));
        
        if (dto.getName() != null) {
            service.setName(dto.getName());
        }
        if (dto.getDescription() != null) {
            service.setDescription(dto.getDescription());
        }
        if (dto.getCoverImage() != null) {
            service.setCoverImage(dto.getCoverImage());
        }
        if (dto.getStatus() != null) {
            service.setStatus(dto.getStatus());
        }
        if (dto.getPrice() != null) {
            service.setPrice(dto.getPrice());
        }
        if (dto.getPricingModel() != null) {
            service.setPricingModel(dto.getPricingModel());
        }
        if (dto.getMaxCapacity() != null) {
            service.setMaxCapacity(dto.getMaxCapacity());
        }
        if (dto.getBookingDiscount() != null) {
            service.setBookingDiscount(dto.getBookingDiscount());
        }
        
        HotelService updated = hotelServiceRepository.save(service);
        return convertToDto(updated);
    }
    
    /**
     * Soft delete service
     */
    @Transactional
    public void deleteService(Long id) {
        HotelService service = hotelServiceRepository.findById(id)
                .filter(HotelService::getIsActive)
                .orElseThrow(() -> new ResourceNotFoundException("Hotel service not found with id: " + id));
        
        service.setIsActive(false);
        hotelServiceRepository.save(service);
    }
    
    /**
     * Get services by status
     */
    @Transactional(readOnly = true)
    public List<HotelServiceDto> getServicesByStatus(Long hotelId, String status) {
        return hotelServiceRepository.findByHotelIdAndStatus(hotelId, status)
                .stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }
    
    /**
     * Convert entity to DTO
     */
    private HotelServiceDto convertToDto(HotelService service) {
        HotelServiceDto dto = new HotelServiceDto();
        dto.setId(service.getId());
        dto.setHotelId(service.getHotel().getId());
        dto.setName(service.getName());
        dto.setDescription(service.getDescription());
        dto.setCoverImage(service.getCoverImage());
        dto.setStatus(service.getStatus());
        dto.setPrice(service.getPrice());
        dto.setPricingModel(service.getPricingModel());
        dto.setMaxCapacity(service.getMaxCapacity());
        dto.setBookingDiscount(service.getBookingDiscount());
        dto.setIsActive(service.getIsActive());
        return dto;
    }
}
