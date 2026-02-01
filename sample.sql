-- CREATE TABLE users(
--     id SERIAL PRIMARY KEY,
--     name VARCHAR (100) NOT NULL,
--     age INTEGER NOT NULL,
--     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
-- );

-- INSERT INTO users (name,age) VALUES ('ryuma', 27);
-- INSERT INTO users (name,age) VALUES ('ai', 26);

CREATE TABLE audio_files (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    file_name VARCHAR(255) NOT NULL COMMENT '音声ファイル名',
    file_path VARCHAR(500) NOT NULL COMMENT 'ファイルパス（/audio/C_major.mp3など）',
    chord_name VARCHAR(50) NOT NULL COMMENT 'コード名（正解）',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_file_path (file_path)
);
ALTER TABLE audio_files 
ADD COLUMN is_progression BOOLEAN DEFAULT FALSE;

INSERT INTO audio_files (file_name, file_path, chord_name, is_progression) VALUES
('c_major.mp3', '/audio/c_major.mp3', 'C', false);