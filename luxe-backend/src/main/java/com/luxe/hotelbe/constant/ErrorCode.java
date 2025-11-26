package com.luxe.hotelbe.constant;

import lombok.Getter;
import org.springframework.http.HttpStatus;

@Getter
public enum ErrorCode {

    //Token
    TOKEN_EXPIRED(401, HttpStatus.UNAUTHORIZED, "Token has expired"),
    TOKEN_INVALID(401, HttpStatus.UNAUTHORIZED, "Token is invalid"),
    SIGNATURE_INVALID(401, HttpStatus.UNAUTHORIZED, "Token signature is invalid"),
    TOKEN_REVOKED(401, HttpStatus.UNAUTHORIZED, "Token has been revoked"),
    TOKEN_MALFORMED(401, HttpStatus.UNAUTHORIZED, "Token is malformed"),

    //User
    EMAIL_EXISTED(1000, HttpStatus.BAD_REQUEST, "Email already exists"),
    CITIZEN_ID_EXISTED(1017, HttpStatus.BAD_REQUEST, "Citizen ID already exists"),
    PHONE_EXISTED(1018, HttpStatus.BAD_REQUEST, "Phone already exists"),
    USER_NOT_FOUND(404, HttpStatus.NOT_FOUND, "User not found"),
    INVALID_USERNAME_OR_PASSWORD(401, HttpStatus.UNAUTHORIZED, "Invalid username or password"),
    ACCOUNT_DISABLED(403, HttpStatus.FORBIDDEN, "Account is disabled"),
    INVALID_VERIFICATION_CODE(400, HttpStatus.BAD_REQUEST, "Invalid verification code"),

    //Authentication
    AUTHENTICATION_FAILED(401, HttpStatus.UNAUTHORIZED, "Authentication failed"),

    //Payment
    PAYMENT_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Payment not found"),

    //Customer
    CUSTOMER_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Customer not found"),

    //Hold
    HOLD_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Hold not found"),

    //Booking
    BOOKING_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Booking not found"),

    //General
    BAD_REQUEST (400,HttpStatus.BAD_REQUEST, HttpStatus.BAD_REQUEST.getReasonPhrase()),
    NOT_FOUND (404, HttpStatus.NOT_FOUND, HttpStatus.NOT_FOUND.getReasonPhrase()),
    UNAUTHORIZED(401, HttpStatus.UNAUTHORIZED, HttpStatus.UNAUTHORIZED.getReasonPhrase()),
    INTERNAL_SERVER_ERROR (500, HttpStatus.INTERNAL_SERVER_ERROR, HttpStatus.INTERNAL_SERVER_ERROR.getReasonPhrase()),

    //Exist
    ROLE_NAME_EXIST (1001, HttpStatus.BAD_REQUEST, "Role name already exists"),
    CUSTOMER_EMAIL_EXIST(1002, HttpStatus.BAD_REQUEST, "Customer email already exists"),
    ROLE_NAME_NOT_FOUND(1003, HttpStatus.BAD_REQUEST, "Role name not found"),

    //Package
    PACKAGE_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Package not found"),

    //Restriction
    RESTRICTION_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Restriction not found"),

    //RoomType
    ROOM_TYPE_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Room type not found"),

    //Room
    ROOM_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Room not found"),

    //Hotels
    HOTEL_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Hotel not found"),

    //Inventory
    INVENTORY_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Inventory not found"),
    INVENTORY_ALREADY_EXISTS(1003, HttpStatus.BAD_REQUEST, "Inventory already exists for the given hotel and date"),
    INVENTORY_DATE_INVALID(1004, HttpStatus.BAD_REQUEST, "Inventory date is invalid"),
    INSUFFICIENT_INVENTORY(400, HttpStatus.BAD_REQUEST, "Insufficient inventory available for the requested quantity"),
    
    //RatePlan
    RATE_PLAN_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Rate plan not found"),
    RATE_PLAN_CODE_EXISTS(1002, HttpStatus.BAD_REQUEST, "Rate plan code already exists"),
    
    //Rate
    RATE_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Rate not found"),
    RATE_ALREADY_EXISTS(1005, HttpStatus.BAD_REQUEST, "Rate already exists for the given hotel, room type, rate plan and date"),
    INVALID_DATE_RANGE(1006, HttpStatus.BAD_REQUEST, "Invalid date range"),
    
    //Restriction
    RESTRICTION_ALREADY_EXISTS(1007, HttpStatus.BAD_REQUEST, "Restriction already exists for the given hotel, room type, date and scope"),
    INVALID_SCOPE(1008, HttpStatus.BAD_REQUEST, "Invalid scope. Must be ALL, DIRECT, or OTA"),
    INVALID_LOS_RANGE(1009, HttpStatus.BAD_REQUEST, "Minimum length of stay cannot be greater than maximum length of stay"),
    
    //Ticket
    TICKET_NOT_FOUND(404, HttpStatus.NOT_FOUND, "Ticket not found"),
    TICKET_INVALID(1010, HttpStatus.BAD_REQUEST, "Ticket is invalid"),
    TICKET_ALREADY_USED(1011, HttpStatus.BAD_REQUEST, "Ticket has already been used"),
    TICKET_EXPIRED(1012, HttpStatus.BAD_REQUEST, "Ticket has expired"),
    TICKET_INSUFFICIENT_BALANCE(1013, HttpStatus.BAD_REQUEST, "Ticket has insufficient remaining balance");

    int code;
    HttpStatus httpStatus;
    String description;

    ErrorCode(int code, HttpStatus httpStatus, String description) {
        this.code = code;
        this.httpStatus = httpStatus;
        this.description = description;
    }
}
