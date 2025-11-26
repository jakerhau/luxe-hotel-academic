package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RoleRepository extends JpaRepository<Role, String> {
    boolean existsRoleByName(String name);

    Role findByName(String name);
    
    List<Role> findByIsActiveTrue();
}
