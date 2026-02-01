package com.github.RyumaF.gigcode.entity;

import java.time.LocalDateTime;
import jakarta.persistence.*;

@Entity
@Table(name = "audio_files")
public class AudioFile {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "file_name", nullable = false)
    private String fileName;

    @Column(name = "file_path", nullable = false)
    private String filePath;

    @Column(name = "chord_name", nullable = false)
    private String chordName;

    @Column(name = "is_progression")
    private Boolean isProgression = false;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    // コンストラクタ
    public AudioFile() {}

    public AudioFile(String fileName, String filePath, String chordName, Boolean isProgression) {
        this.fileName = fileName;
        this.filePath = filePath;
        this.chordName = chordName;
        this.isProgression = isProgression;
        this.createdAt = LocalDateTime.now();
    }

    // getter/setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }
    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }
    public String getChordName() { return chordName; }
    public void setChordName(String chordName) { this.chordName = chordName; }
    public Boolean getIsProgression() { return isProgression; }
    public void setIsProgression(Boolean isProgression) { this.isProgression = isProgression; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}