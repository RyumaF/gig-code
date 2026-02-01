package com.github.RyumaF.gigcode.controller;

import com.github.RyumaF.gigcode.entity.AudioFile;
import com.github.RyumaF.gigcode.service.AudioFileService;

import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

@RestController
@RequestMapping("/api/audio")
public class AudioFileController {

    private final AudioFileService audioFileService;

    public AudioFileController(AudioFileService audioFileService) {
        this.audioFileService = audioFileService;
    }

    @GetMapping("/{name}")
    public ResponseEntity<Resource> getAudio(@PathVariable String name) throws IOException {
        // 開発用に固定ファイルを返す想定
        ClassPathResource resource = new ClassPathResource("audio/" + name + ".mp3");

        if (!resource.exists()) {
            return ResponseEntity.notFound().build();
        }

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType("audio/mpeg"))
                .body(resource);
    }

    @GetMapping("/files")
    public List<AudioFile> getAllAudioFiles() {
        return audioFileService.getAllAudioFiles();
    }

    @GetMapping("/chords")
    public List<AudioFile> getChords() {
        return audioFileService.getChords(); // is_progression = false
    }

    @GetMapping("/progressions")
    public List<AudioFile> getProgressions() {
        return audioFileService.getProgressions(); // is_progression = true
    }
}