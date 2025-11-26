package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.entity.*;
import com.luxe.hotelbe.repository.*;
import com.luxe.hotelbe.service.FolioService;
import com.luxe.hotelbe.exception.AppException;
import com.luxe.hotelbe.constant.ErrorCode;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

/**
 * FolioServiceImp - Service implementation for folio management
 * 
 * This service handles:
 * - Creating folios for bookings with payments
 * - Closing folios
 * - Managing folio lines (charges, payments, adjustments)
 */
@Service
@RequiredArgsConstructor
@FieldDefaults(makeFinal = true, level = lombok.AccessLevel.PRIVATE)
@Slf4j
public class FolioServiceImp implements FolioService {

    BookingRepository bookingRepository;
    PaymentRepository paymentRepository;
    FolioRepository folioRepository;
    FolioLineRepository folioLineRepository;

    @Override
    @Transactional
    public Folio createFolioForPayment(Long bookingId, Long paymentId) {
        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));
        
        Payment payment = paymentRepository.findById(paymentId)
                .orElseThrow(() -> new AppException(ErrorCode.PAYMENT_NOT_FOUND));

        // Gắn Payment vào Booking
        payment.setBooking(booking);
        paymentRepository.save(payment);

        // Tạo Folio
        Folio folio = new Folio();
        folio.setBooking(booking);
        folio.setState("OPEN");
        folio.setTotal(booking.getTotalPrice());
        folio.setCurrency(booking.getCurrency());
        folio = folioRepository.save(folio);

        // Tạo FolioLine
        FolioLine folioLine = new FolioLine();
        folioLine.setFolio(folio);
        folioLine.setLineType("PAYMENT");
        folioLine.setDate(LocalDate.now());
        folioLine.setDescription("Payment for booking " + booking.getCode());
        folioLine.setQty(BigDecimal.ONE);
        folioLine.setUnitPrice(payment.getAmount());
        folioLine.setAmount(payment.getAmount());
        folioLine.setTaxJson("{}");
        folioLineRepository.save(folioLine);

        // Gắn Folio vào Payment
        payment.setFolio(folio);
        paymentRepository.save(payment);

        log.info("Folio and FolioLine created for booking {}", booking.getCode());
        
        return folio;
    }

    @Override
    @Transactional
    public void closeFolio(Long bookingId) {
        Folio folio = folioRepository.findByBookingId(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));
        
        folio.setState("CLOSED");
        folioRepository.save(folio);
        
        log.info("Folio closed for booking {}", bookingId);
    }

    @Override
    public Optional<Folio> getFolioByBookingId(Long bookingId) {
        return folioRepository.findByBookingId(bookingId);
    }

    @Override
    @Transactional
    public FolioLine addChargeToFolio(Long bookingId, String description, BigDecimal amount, BigDecimal qty) {
        Booking booking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.BOOKING_NOT_FOUND));

        Folio folio = folioRepository.findByBookingId(bookingId)
                .orElseThrow(() -> new AppException(ErrorCode.NOT_FOUND));

        // Validate folio is OPEN
        if (!"OPEN".equals(folio.getState())) {
            throw new AppException(ErrorCode.BAD_REQUEST);
        }

        // Create FolioLine for charge
        FolioLine folioLine = new FolioLine();
        folioLine.setFolio(folio);
        folioLine.setLineType("CHARGE");
        folioLine.setDate(LocalDate.now());
        folioLine.setDescription(description);
        folioLine.setQty(qty != null ? qty : BigDecimal.ONE);
        folioLine.setUnitPrice(amount);
        folioLine.setAmount(amount.multiply(folioLine.getQty()));
        folioLine.setTaxJson("{}");
        folioLineRepository.save(folioLine);

        // Update folio total
        folio.setTotal(folio.getTotal().add(folioLine.getAmount()));
        folioRepository.save(folio);

        log.info("Charge added to folio for booking {}: {} - Amount: {}", 
                booking.getCode(), description, folioLine.getAmount());
        
        return folioLine;
    }
}

