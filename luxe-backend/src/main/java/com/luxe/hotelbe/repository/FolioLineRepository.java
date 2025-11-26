package com.luxe.hotelbe.repository;

import com.luxe.hotelbe.entity.FolioLine;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FolioLineRepository extends JpaRepository<FolioLine, Long> {
    List<FolioLine> findByFolioId(Long folioId);
}

