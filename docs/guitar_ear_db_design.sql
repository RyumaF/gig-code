-- ギター耳コピクイズアプリ データベース設計
-- Spring Boot (Java 21) + React用
-- 基礎コードモード特化版

-- 1. クイズモードマスターテーブル
CREATE TABLE quiz_modes (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    display_name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE quiz_modes IS 'クイズモードマスターテーブル';
COMMENT ON COLUMN quiz_modes.name IS 'モード名（BASIC, HIGH_LEVEL, PROGRESSION等）';
COMMENT ON COLUMN quiz_modes.display_name IS '表示用モード名';

-- 2. コードタイプマスターテーブル
CREATE TABLE chord_types (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE,
    display_name VARCHAR(50) NOT NULL,
    symbol VARCHAR(20) NOT NULL, -- 表示用記号（例：7, m7, m7♭5）
    description TEXT,
    quiz_mode_id BIGINT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_chord_type_mode FOREIGN KEY (quiz_mode_id) REFERENCES quiz_modes(id)
);

COMMENT ON TABLE chord_types IS 'コードタイプマスターテーブル';
COMMENT ON COLUMN chord_types.name IS 'コードタイプ名（MAJOR, MINOR, MINOR_SEVENTH, MINOR_SEVENTH_FLAT5, DOMINANT_SEVENTH等）';
COMMENT ON COLUMN chord_types.symbol IS 'コード記号（7, m7, m7♭5等）';

-- 3. 基本コードマスターテーブル
CREATE TABLE chords (
    id BIGSERIAL PRIMARY KEY,
    root_note VARCHAR(10) NOT NULL, -- C, D, E, F, G, A, B
    chord_type_id BIGINT NOT NULL,
    name VARCHAR(20) NOT NULL UNIQUE, -- 完全なコード名（C, Dm7, G7等）
    display_name VARCHAR(50) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_chord_type FOREIGN KEY (chord_type_id) REFERENCES chord_types(id)
);

COMMENT ON TABLE chords IS '基本コードマスターテーブル';
COMMENT ON COLUMN chords.root_note IS 'ルート音（C, D, E等）';
COMMENT ON COLUMN chords.name IS '完全なコード名（C, Am7, G7等）';

-- 4. 音声ファイル管理テーブル
CREATE TABLE audio_files (
    id BIGSERIAL PRIMARY KEY,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL UNIQUE,
    chord_id BIGINT NOT NULL,
    duration_seconds DECIMAL(5,2),
    file_size_bytes BIGINT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_audio_chord FOREIGN KEY (chord_id) REFERENCES chords(id)
);

COMMENT ON TABLE audio_files IS '音声ファイル管理テーブル';
COMMENT ON COLUMN audio_files.file_path IS 'ファイルパス（/audio/C_major.mp3等）';
COMMENT ON COLUMN audio_files.duration_seconds IS '音声ファイルの長さ（秒）';

-- 5. ゲームセッションテーブル
CREATE TABLE game_sessions (
    id BIGSERIAL PRIMARY KEY,
    session_key VARCHAR(100) NOT NULL UNIQUE, -- フロントエンド用セッションキー
    quiz_mode_id BIGINT NOT NULL,
    total_questions INTEGER NOT NULL DEFAULT 10,
    current_question_number INTEGER DEFAULT 0,
    correct_answers INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'IN_PROGRESS', -- IN_PROGRESS, COMPLETED, ABANDONED
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    
    CONSTRAINT fk_session_quiz_mode FOREIGN KEY (quiz_mode_id) REFERENCES quiz_modes(id)
);

COMMENT ON TABLE game_sessions IS 'ゲームセッション管理テーブル';
COMMENT ON COLUMN game_sessions.session_key IS 'フロントエンド用のセッション識別キー';

-- 6. クイズ結果テーブル
CREATE TABLE quiz_results (
    id BIGSERIAL PRIMARY KEY,
    game_session_id BIGINT NOT NULL,
    question_number INTEGER NOT NULL,
    audio_file_id BIGINT NOT NULL,
    correct_chord_type VARCHAR(30) NOT NULL, -- 正解のコードタイプ
    user_answer_chord_type VARCHAR(30), -- ユーザーの回答コードタイプ
    is_correct BOOLEAN,
    response_time_ms INTEGER, -- 回答時間（ミリ秒）
    played_count INTEGER DEFAULT 1, -- 音声再生回数
    answered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_result_session FOREIGN KEY (game_session_id) REFERENCES game_sessions(id) ON DELETE CASCADE,
    CONSTRAINT fk_result_audio FOREIGN KEY (audio_file_id) REFERENCES audio_files(id),
    CONSTRAINT uk_session_question UNIQUE (game_session_id, question_number)
);

COMMENT ON TABLE quiz_results IS 'クイズ結果詳細テーブル';
COMMENT ON COLUMN quiz_results.correct_chord_type IS '正解のコードタイプ（MAJOR, MINOR等）';
COMMENT ON COLUMN quiz_results.user_answer_chord_type IS 'ユーザーが回答したコードタイプ';
COMMENT ON COLUMN quiz_results.response_time_ms IS '回答にかかった時間';
COMMENT ON COLUMN quiz_results.played_count IS '音声を再生した回数';

-- インデックス作成
CREATE INDEX idx_chord_types_quiz_mode ON chord_types(quiz_mode_id);
CREATE INDEX idx_chords_chord_type ON chords(chord_type_id);
CREATE INDEX idx_chords_root_note ON chords(root_note);
CREATE INDEX idx_audio_files_chord ON audio_files(chord_id);
CREATE INDEX idx_game_sessions_status ON game_sessions(status);
CREATE INDEX idx_game_sessions_started_at ON game_sessions(started_at);
CREATE INDEX idx_quiz_results_session ON quiz_results(game_session_id);
CREATE INDEX idx_quiz_results_answered_at ON quiz_results(answered_at);

-- マスターデータ挿入

-- 1. クイズモードデータ
INSERT INTO quiz_modes (name, display_name, description, sort_order) VALUES
('BASIC', '基礎コード', 'major, minor, minor7th, minor7♭5, 7thの5種類', 1),
('HIGH_LEVEL', 'ハイレベル', '基礎コード + 9th, dim7th等の上級コード', 2),
('PROGRESSION', 'コード進行', '1645進行等のコード進行を当てる', 3);

-- 2. コードタイプデータ（基礎モード）
INSERT INTO chord_types (name, display_name, symbol, quiz_mode_id, sort_order) VALUES
-- 基礎モード用
('MAJOR', 'メジャーコード', '', 1, 1),
('MINOR', 'マイナーコード', 'm', 1, 2),
('MINOR_SEVENTH', 'マイナー7th', 'm7', 1, 3),
('MINOR_SEVENTH_FLAT5', 'マイナー7♭5', 'm7♭5', 1, 4),
('DOMINANT_SEVENTH', '7thコード', '7', 1, 5);

-- 将来のハイレベルモード用（参考）
INSERT INTO chord_types (name, display_name, symbol, quiz_mode_id, sort_order) VALUES
('MAJOR_SEVENTH', 'メジャー7th', 'M7', 2, 1),
('NINTH', '9thコード', '9', 2, 2),
('DIMINISHED_SEVENTH', 'ディミニッシュ7th', 'dim7', 2, 3);

-- 3. 基本コードデータ（基礎モード用）
INSERT INTO chords (root_note, chord_type_id, name, display_name) VALUES
-- Cキーの基礎コード
('C', 1, 'C', 'Cメジャー'),
('A', 2, 'Am', 'Aマイナー'),
('A', 3, 'Am7', 'Aマイナー7th'),
('B', 4, 'Bm7♭5', 'Bマイナー7♭5'),
('G', 5, 'G7', 'G7'),

-- 追加の基礎コード例
('F', 1, 'F', 'Fメジャー'),
('D', 2, 'Dm', 'Dマイナー'),
('D', 3, 'Dm7', 'Dマイナー7th'),
('E', 2, 'Em', 'Eマイナー'),
('E', 3, 'Em7', 'Eマイナー7th'),
('C', 5, 'C7', 'C7'),
('F', 5, 'F7', 'F7');

-- 4. サンプル音声ファイル（基礎モード用）
INSERT INTO audio_files (file_name, file_path, chord_id, duration_seconds) VALUES
-- 基本の5種類
('C_major.mp3', '/audio/basic/C_major.mp3', 1, 3.0),
('Am_minor.mp3', '/audio/basic/Am_minor.mp3', 2, 3.0),
('Am7_minor7.mp3', '/audio/basic/Am7_minor7.mp3', 3, 3.0),
('Bm7b5_minor7flat5.mp3', '/audio/basic/Bm7b5_minor7flat5.mp3', 4, 3.0),
('G7_dominant7.mp3', '/audio/basic/G7_dominant7.mp3', 5, 3.0),

-- 追加のバリエーション
('F_major.mp3', '/audio/basic/F_major.mp3', 6, 3.0),
('Dm_minor.mp3', '/audio/basic/Dm_minor.mp3', 7, 3.0),
('Dm7_minor7.mp3', '/audio/basic/Dm7_minor7.mp3', 8, 3.0),
('Em_minor.mp3', '/audio/basic/Em_minor.mp3', 9, 3.0),
('Em7_minor7.mp3', '/audio/basic/Em7_minor7.mp3', 10, 3.0),
('C7_dominant7.mp3', '/audio/basic/C7_dominant7.mp3', 11, 3.0),
('F7_dominant7.mp3', '/audio/basic/F7_dominant7.mp3', 12, 3.0);

-- 確認用クエリ

-- 基礎モード用のコードタイプとコードの確認
SELECT 
    qm.display_name as mode_name,
    ct.display_name as chord_type_name,
    ct.symbol,
    c.name as chord_name,
    c.display_name as chord_display_name,
    af.file_path
FROM quiz_modes qm
JOIN chord_types ct ON qm.id = ct.quiz_mode_id
JOIN chords c ON ct.id = c.chord_type_id
LEFT JOIN audio_files af ON c.id = af.chord_id
WHERE qm.name = 'BASIC'
ORDER BY ct.sort_order, c.name;

-- 基礎モードでランダム問題取得（API用）
SELECT 
    af.id as audio_file_id,
    af.file_path,
    c.name as correct_chord,
    ct.name as correct_chord_type,
    ct.display_name as correct_chord_type_display,
    ct.symbol
FROM audio_files af
JOIN chords c ON af.chord_id = c.id
JOIN chord_types ct ON c.chord_type_id = ct.id
JOIN quiz_modes qm ON ct.quiz_mode_id = qm.id
WHERE qm.name = 'BASIC' AND af.is_active = true
ORDER BY RANDOM()
LIMIT 10;

-- 基礎モード用選択肢生成（5択）
SELECT DISTINCT
    ct.name as chord_type,
    ct.display_name,
    ct.symbol
FROM chord_types ct
JOIN quiz_modes qm ON ct.quiz_mode_id = qm.id
WHERE qm.name = 'BASIC' AND ct.is_active = true
ORDER BY ct.sort_order;

-- ゲームセッション作成例
/*
INSERT INTO game_sessions (session_key, quiz_mode_id, total_questions)
SELECT 
    'session_' || EXTRACT(EPOCH FROM NOW())::TEXT,
    qm.id,
    10
FROM quiz_modes qm
WHERE qm.name = 'BASIC';
*/