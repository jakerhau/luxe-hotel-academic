package com.luxe.hotelbe.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Temporal;
import jakarta.persistence.TemporalType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Date;

@Data
@Entity(name ="invalid_token")
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class InvalidToken {
    @Id
    String id;

    @Temporal(TemporalType.TIMESTAMP)
    Date expiresTime;
}
