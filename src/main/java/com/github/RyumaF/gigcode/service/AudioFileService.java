package com.github.RyumaF.gigcode.service;

import com.github.RyumaF.gigcode.entity.AudioFile;
import com.github.RyumaF.gigcode.repository.AudioFileRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AudioFileService {
    
    private final AudioFileRepository audioFileRepository;

    public AudioFileService(AudioFileRepository audioFileRepository) {
        this.audioFileRepository = audioFileRepository;
    }

    public List<AudioFile> getAllAudioFiles() {
        return audioFileRepository.findAll();
    }

    public List<AudioFile> getChords() {
        return audioFileRepository.findByIsProgressionFalse();
    }

    public List<AudioFile> getProgressions() {
        return audioFileRepository.findByIsProgressionTrue();
    }
}