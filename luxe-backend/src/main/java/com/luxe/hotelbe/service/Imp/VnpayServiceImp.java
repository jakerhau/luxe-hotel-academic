package com.luxe.hotelbe.service.Imp;

import com.luxe.hotelbe.config.VNPayConfig;
import com.luxe.hotelbe.dto.response.PaymentResponse;
import com.luxe.hotelbe.entity.Payment;
import com.luxe.hotelbe.repository.PaymentRepository;
import com.luxe.hotelbe.service.VnpayService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.SortedMap;
import java.util.TimeZone;
import java.util.TreeMap;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class VnpayServiceImp implements VnpayService {

    PaymentRepository paymentRepository;

    @Override
    public String buildPaymentUrl(int total, String orderInfor, String urlReturn) {
        String vnp_Version = "2.1.0";
        String vnp_Command = "pay";
        String vnp_TxnRef = VNPayConfig.getRandomNumber(8);
        String vnp_IpAddr = "127.0.0.1";
        String vnp_TmnCode = VNPayConfig.vnp_TmnCode;
        String orderType = "order-type";

        Map<String, String> vnp_Params = new HashMap<>();
        vnp_Params.put("vnp_Version", vnp_Version);
        vnp_Params.put("vnp_Command", vnp_Command);
        vnp_Params.put("vnp_TmnCode", vnp_TmnCode);
        vnp_Params.put("vnp_Amount", String.valueOf(total*100));
        vnp_Params.put("vnp_CurrCode", "VND");
        vnp_Params.put("vnp_TxnRef", vnp_TxnRef);
        vnp_Params.put("vnp_OrderInfo", orderInfor);
        vnp_Params.put("vnp_OrderType", orderType);

        String locate = "vn";
        vnp_Params.put("vnp_Locale", locate);

        // Use return URL from config (frontend callback URL)
        String returnUrl = VNPayConfig.vnp_Returnurl;
        vnp_Params.put("vnp_ReturnUrl", returnUrl);
        
        vnp_Params.put("vnp_IpAddr", vnp_IpAddr);

        Calendar cld = Calendar.getInstance(TimeZone.getTimeZone("Etc/GMT+7"));
        SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
        String vnp_CreateDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_CreateDate", vnp_CreateDate);

        cld.add(Calendar.MINUTE, 15);
        String vnp_ExpireDate = formatter.format(cld.getTime());
        vnp_Params.put("vnp_ExpireDate", vnp_ExpireDate);

        List<String> fieldNames = new ArrayList<>(vnp_Params.keySet());
        Collections.sort(fieldNames);
        StringBuilder hashData = new StringBuilder();
        StringBuilder query = new StringBuilder();
        Iterator<String> itr = fieldNames.iterator();
        while (itr.hasNext()) {
            String fieldName = itr.next();
            String fieldValue = vnp_Params.get(fieldName);
            if (fieldValue != null && !fieldValue.isEmpty()) {
                hashData.append(fieldName);
                hashData.append('=');
                String encValue = urlEncode(fieldValue);
                hashData.append(encValue);

                String encName = urlEncode(fieldName);
                query.append(encName);
                query.append('=');
                query.append(encValue);
                if (itr.hasNext()) {
                    query.append('&');
                    hashData.append('&');
                }
            }
        }
        String queryUrl = query.toString();
        String vnp_SecureHash = VNPayConfig.hmacSHA512(VNPayConfig.vnp_HashSecret, hashData.toString());
        queryUrl += "&vnp_SecureHash=" + vnp_SecureHash;
        String paymentUrl = VNPayConfig.vnp_PayUrl + "?" + queryUrl;
        return paymentUrl;
    }


    @Override
    public PaymentResponse callback(HttpServletRequest request) {
        Map<String, String> params = extractParams(request);

        String providedHash = params.remove("vnp_SecureHash");
        params.remove("vnp_SecureHashType");

        String computed = computeSecureHash(params);

        PaymentResponse resp = new PaymentResponse();

        if (providedHash == null || !providedHash.equalsIgnoreCase(computed)) {
            resp.setStatus("97");
            resp.setMessage("Invalid signature");
            resp.setPaymentUrl(null);
            return resp;
        }

        String responseCode = params.getOrDefault("vnp_ResponseCode", "");
        String txnStatus = params.getOrDefault("vnp_TransactionStatus", "");
        boolean success = "00".equals(responseCode) && (txnStatus.isEmpty() || "00".equals(txnStatus));

        BigDecimal amount = parseAmount(params.get("vnp_Amount"));
        String orderInfo = params.get("vnp_OrderInfo");
        String bankCode = params.get("vnp_BankCode");
        String cardType = params.get("vnp_CardType");

        Payment payment = mapToPayment(params, success, amount, orderInfo, bankCode, cardType);
        paymentRepository.save(payment);

        resp.setStatus(success ? "00" : responseCode);
        resp.setMessage(success ? "Success" : "Failed");
        resp.setPaymentUrl(null);
        return resp;
    }


    private Payment mapToPayment(Map<String, String> params, boolean success, BigDecimal amount, String orderInfo, String bankCode, String cardType) {
        String txnRef = params.get("vnp_TxnRef");
        String transactionNo = params.get("vnp_TransactionNo");
        String currency = normalizeCurrency(params.get("vnp_CurrCode"));
        Payment payment = new Payment();
        payment.setInvoiceNo(txnRef);
        payment.setTransactionNo(transactionNo);
        payment.setProvider("VNPAY");
        payment.setStatus(success ? "SUCCESS" : "FAILED");
        payment.setAmount(amount);
        payment.setCurrency(currency);
        payment.setOrderInfo(orderInfo);
        payment.setBankCode(bankCode);
        payment.setCardType(cardType);
        return payment;
    }

    private Map<String, String> extractParams(HttpServletRequest request) {
        Map<String, String> params = new HashMap<>();
        request.getParameterMap().forEach((k, v) -> {
            if (v != null && v.length > 0) params.put(k, v[0]);
        });
        return params;
    }

    private String computeSecureHash(Map<String, String> params) {
        SortedMap<String, String> sorted = new TreeMap<>(params);
        StringBuilder data = new StringBuilder();
        for (Map.Entry<String, String> e : sorted.entrySet()) {
            String key = e.getKey();
            String value = e.getValue();
            if (value == null || value.isBlank()) continue;
            if (!data.isEmpty()) data.append('&');
            String encKey = urlEncode(key);
            String encVal = urlEncode(value);
            data.append(encKey).append('=').append(encVal);
        }
        return VNPayConfig.hmacSHA512(VNPayConfig.vnp_HashSecret, data.toString());
    }

    private String urlEncode(String input) {
        String enc = URLEncoder.encode(input, StandardCharsets.US_ASCII);
        enc = enc.replace("+", "%20").replace("*", "%2A").replace("%7E", "~");
        return enc;
    }

    private BigDecimal parseAmount(String amountStr) {
        if (amountStr == null || amountStr.isBlank()) return BigDecimal.ZERO;
        try {
            return new BigDecimal(amountStr).movePointLeft(2);
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }

    private String normalizeCurrency(String curr) {
        if (curr == null || curr.isBlank()) return "VND";
        return curr;
    }

}
