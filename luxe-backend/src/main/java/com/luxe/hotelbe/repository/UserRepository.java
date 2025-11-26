package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    Optional<User> findByEmailAndIsActiveTrue(String email);
    List<User> findByIsActiveTrue();

    Optional<User> findByPort(Integer port);

    Optional<User> findByCitizenId(String citizenId);

    Optional<User> findByPhone(String phone);

    @Query("select max(u.port) from User u where u.port is not null and u.port >= :minPort")
    Integer findMaxPort(@Param("minPort") int minPort);
}
