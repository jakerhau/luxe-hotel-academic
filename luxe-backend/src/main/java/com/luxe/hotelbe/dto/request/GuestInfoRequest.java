package com.luxe.hotelbe.dto.request;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class GuestInfoRequest {
   @NotNull(message = "First name is required")
   private String firstName;
   
   @NotNull(message = "Last name is required") 
   private String lastName;
   
   @NotNull(message = "Email is required")
   private String email;
   
   @NotNull(message = "Phone number is required")
   private String phone;
   
   @NotNull(message = "City is required")
   private String city;
   
   @NotNull(message = "Country is required")
   private String country;

   private String notes;
}
