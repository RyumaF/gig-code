package com.github.RyumaF.gigcode.repository;

import com.github.RyumaF.gigcode.entity.AudioFile;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AudioFileRepository extends JpaRepository<AudioFile, Long> {
    List<AudioFile> findByIsProgressionFalse();  // 単音・コード用
    List<AudioFile> findByIsProgressionTrue();   // コード進行用
}