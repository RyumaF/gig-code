# ギター耳コピトレーニングアプリ要件定義書（簡易版）

## 1. アプリケーション概要

**アプリ名**: GuitarEar（仮）  
**コンセプト**: ギター初心者向けコード判定ゲーム  
**ターゲットユーザー**: ギター初心者、耳コピを始めたい人  
**必須技術**: Java、Docker

## 2. 機能要件

### 2.1 第1段階 - 最小版

#### 基本ゲーム機能
- 基本コード音声再生(メジャーコード、マイナーコード、7thコード、メジャー7thコード、マイナー7thコード、マイナー7♭5thコード)
- 6択クイズ形式
- 10問固定
- 正解・不正解の表示
- 最終スコア表示

#### 画面構成
- トップ画面（ゲーム開始ボタンのみ）
- ゲーム画面（音声再生ボタン + 6択ボタン）
- 結果画面（スコア表示 + もう一度プレイボタン）

### 2.2 第2段階（1ヶ月）- 機能追加

#### 追加機能
- コード数を8個に拡張（C, D, E, F, G, A, Am, Dm）
- 問題数選択（5問、10問、15問）
- 簡単な統計表示（今回のスコア、最高スコア）

### 2.3 第3段階（1ヶ月）- 完成版

#### 最終機能
- 12個の基本コード対応
- 難易度選択（やさしい4コード、普通8コード、難しい12コード）
- 連続正解数表示

## 3. 技術構成（シンプル版）

### 3.1 アプリケーション構成

```
単一のJavaアプリケーション（Spring Boot）
├── Web画面（Thymeleaf）
├── ゲームロジック（ドメイン駆動設計）
│   ├── Domain Layer（ドメイン層）
│   ├── Application Layer（アプリケーション層）
│   └── Infrastructure Layer（インフラ層）
├── 音声ファイル（static/audio/）
└── 簡単なデータ保存（ファイル or H2DB）
```

### 3.2 使用技術

#### 必須技術
- **Java 17** + **Spring Boot 3.x**
- **Docker** + **docker-compose**

#### 追加技術（最小限）
- **Thymeleaf**（Web画面作成）
- **H2 Database**（開発用データベース）
- **Maven**（ビルドツール）

### 3.3 ファイル構成（DDD適用）
```
guitar-ear-app/
├── src/main/java/
│   ├── presentation/           # プレゼンテーション層
│   │   └── controller/        # Web画面制御
│   ├── application/           # アプリケーション層
│   │   ├── service/          # アプリケーションサービス
│   │   └── dto/              # データ転送オブジェクト
│   ├── domain/               # ドメイン層
│   │   ├── model/           # ドメインモデル
│   │   │   ├── game/        # ゲーム集約
│   │   │   ├── chord/       # コード集約
│   │   │   └── player/      # プレイヤー集約
│   │   ├── service/         # ドメインサービス
│   │   └── repository/      # リポジトリインターフェース
│   └── infrastructure/       # インフラストラクチャ層
│       ├── repository/      # リポジトリ実装
│       └── audio/           # 音声ファイル管理
├── src/main/resources/
│   ├── static/audio/        # 音声ファイル
│   ├── templates/           # HTML画面
│   └── application.yml      # 設定ファイル
├── Dockerfile
├── docker-compose.yml
└── pom.xml
```

## 4. ドメイン駆動設計（DDD）適用

### 4.1 ドメインモデル設計

#### Game集約（ゲーム）
```java
// ドメインモデル
class Game {
    private GameId gameId;
    private PlayerId playerId;
    private GameStatus status;
    private Difficulty difficulty;
    private List<Question> questions;
    private Score score;
    
    // ビジネスロジック
    public void startGame() { /* ゲーム開始処理 */ }
    public void answerQuestion(ChordName answer) { /* 回答処理 */ }
    public boolean isCompleted() { /* ゲーム完了判定 */ }
    public void finishGame() { /* ゲーム終了処理 */ }
}

// 値オブジェクト
class Score {
    private final int correctAnswers;
    private final int totalQuestions;
    private final int consecutiveCorrect;
    
    public double getAccuracyRate() {
        return (double) correctAnswers / totalQuestions;
    }
}
```

#### Question集約（問題）
```java
// ドメインモデル
class Question {
    private QuestionId questionId;
    private ChordName correctChord;
    private ChordName playerAnswer;
    private QuestionStatus status;
    
    // ビジネスロジック
    public void answer(ChordName answer) { /* 回答処理 */ }
    public boolean isCorrect() { /* 正解判定 */ }
}

// 値オブジェクト
class ChordName {
    private final String value; // "C", "Am" など
    
    public static ChordName of(String chord) {
        // バリデーション含む
        return new ChordName(chord);
    }
}
```

#### Chord集約（コード）
```java
// ドメインモデル
class Chord {
    private ChordId chordId;
    private ChordName name;
    private ChordType type; // MAJOR, MINOR
    private Difficulty difficulty;
    private AudioFile audioFile;
    
    // ビジネスロジック
    public boolean isPlayable() { /* 再生可能判定 */ }
}

// 値オブジェクト
class AudioFile {
    private final String filePath;
    
    public String getFullPath() {
        return "/static/audio/" + filePath;
    }
}
```

### 4.2 ドメインサービス

#### GameDomainService（ゲームドメインサービス）
```java
@DomainService
class GameDomainService {
    
    public List<Question> generateQuestions(Difficulty difficulty, int count) {
        // 指定難易度に応じた問題生成ロジック
    }
    
    public List<ChordName> createChoices(ChordName correctAnswer) {
        // 4択の選択肢生成ロジック
    }
}
```

### 4.3 リポジトリインターフェース

#### GameRepository（ゲームリポジトリ）
```java
// ドメイン層のインターフェース
public interface GameRepository {
    void save(Game game);
    Optional<Game> findById(GameId gameId);
    List<Game> findByPlayerId(PlayerId playerId);
}
```

#### ChordRepository（コードリポジトリ）
```java
// ドメイン層のインターフェース
public interface ChordRepository {
    List<Chord> findByDifficulty(Difficulty difficulty);
    Optional<Chord> findByName(ChordName chordName);
    List<Chord> findAll();
}
```

### 4.4 アプリケーションサービス

#### GameApplicationService（ゲームアプリケーションサービス）
```java
@ApplicationService
@Transactional
class GameApplicationService {
    
    private final GameRepository gameRepository;
    private final GameDomainService gameDomainService;
    
    public GameDto startGame(StartGameCommand command) {
        // 1. ドメインサービスで問題生成
        List<Question> questions = gameDomainService
            .generateQuestions(command.getDifficulty(), command.getQuestionCount());
        
        // 2. ゲーム集約作成
        Game game = new Game(
            GameId.generate(),
            command.getPlayerId(),
            command.getDifficulty(),
            questions
        );
        
        // 3. ゲーム開始
        game.startGame();
        
        // 4. 永続化
        gameRepository.save(game);
        
        // 5. DTOに変換して返却
        return GameDto.from(game);
    }
    
    public AnswerResultDto answerQuestion(AnswerQuestionCommand command) {
        // 1. ゲーム取得
        Game game = gameRepository.findById(command.getGameId())
            .orElseThrow(() -> new GameNotFoundException());
        
        // 2. 回答処理（ドメインロジック）
        game.answerQuestion(command.getAnswer());
        
        // 3. 永続化
        gameRepository.save(game);
        
        // 4. 結果をDTOで返却
        return AnswerResultDto.from(game.getCurrentQuestion());
    }
}
```

## 5. データ設計（DDD適用）

### 5.1 集約設計の考慮事項

#### トランザクション境界
- **Game集約**: 一つのゲームセッション全体を管理
- **Question集約**: Game集約の一部として管理
- **Chord集約**: マスターデータとして独立管理

#### 整合性の保証
- ゲーム内の問題と回答の整合性はGame集約内で保証
- コード情報の整合性はChord集約内で保証

## 6. 画面設計

### 6.1 画面一覧

#### トップ画面 (`/`)
- タイトル表示
- 「ゲーム開始」ボタン
- 難易度選択（第3段階で追加）

#### ゲーム画面 (`/game`)
- 問題番号表示（例：「3問目 / 10問」）
- 「♪ 音を聞く」ボタン
- 4つの選択肢ボタン
- 現在のスコア表示

#### 結果画面 (`/result`)
- 最終スコア表示
- 正答率表示
- 「もう一度プレイ」ボタン

## 7. 開発スケジュール（4ヶ月）

### 8.1 第1段階（2ヶ月）

#### Week 1-2: 環境構築 + DDD設計
- Java + Spring Boot プロジェクト作成
- DDD構成でのパッケージ設計
- ドメインモデルの基本設計
- Docker環境構築

#### Week 3-4: ドメイン層実装
- Chord集約実装
- Game集約実装
- Question集約実装
- ドメインサービス実装

#### Week 5-6: アプリケーション層・インフラ層実装
- アプリケーションサービス実装
- リポジトリ実装（H2DB）
- 音声ファイル準備・管理

#### Week 7-8: プレゼンテーション層・完成
- Controller実装
- Thymeleafテンプレート作成
- 動作テスト・デバッグ

### 7.2 第2段階（1ヶ月）
- コード数拡張（ドメインモデル修正）
- 問題数選択機能（Game集約拡張）
- 簡単な統計機能

### 7.3 第3段階（1ヶ月）
- 全12コード対応
- 難易度選択機能（Difficulty値オブジェクト活用）
- UI改善・仕上げ

## 8. 音声ファイル戦略

### 7.1 第1段階
- **フリー素材使用**: フリーのギターコード音源をダウンロード
- **ファイル形式**: MP3（軽量化優先）
- **必要ファイル数**: 4個のみ

### 8.2 後の段階
- 最終的には12ファイル
- 統一した音質・長さに調整

## 9. Docker構成

### 9.1 Dockerfile（例）
```dockerfile
FROM openjdk:17-jdk-slim
COPY target/guitar-ear-app.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app.jar"]
```

### 9.2 docker-compose.yml（例）
```yaml
version: '3.8'
services:
  app:
    build: .
    ports:
      - "8080:8080"
    volumes:
      - "./audio:/app/audio"
```

## 10. 成功の指標（シンプル版）

### 10.1 技術的な成功
- アプリが正常に動作する
- Dockerで問題なく起動する
- 音声が正しく再生される

### 10.2 機能的な成功
- 4つのコードを判定できる
- スコアが正しく計算される
- 繰り返しプレイできる

## 11. 将来の拡張案（参考）

### 11.1 簡単な拡張
- コード数追加
- 制限時間機能
- 効果音追加

### 11.2 本格的な拡張
- ユーザー登録機能
- 学習履歴保存
- ランキング機能

## 12. 開発のポイント（DDD学習含む）

### 12.1 初心者向けアドバイス
1. **ドメインモデルから開始**: まずビジネスロジックを明確にする
2. **集約の境界を意識**: データの整合性を保つ範囲を明確にする
3. **値オブジェクトの活用**: プリミティブ型をラップして意味を明確化

### 12.2 学習効果
- **Spring Bootの基本**: 従来のWeb開発手法を習得
- **DDDの実践**: ドメイン駆動設計の考え方を実際に体験
- **レイヤードアーキテクチャ**: 適切な責務分離を学習
- **Dockerの活用**: コンテナ技術の実践的活用

### 12.3 DDD学習のメリット
- **保守性向上**: ビジネスロジックが集約に集中し、変更に強い設計
- **テストしやすさ**: ドメインロジックが独立しているため単体テストが容易
- **拡張性**: 新機能追加時にドメインモデルを拡張するだけで対応可能

### 12.4 完成後の展開
- GitHubでのソースコード公開
- 技術ブログでの開発過程記事化
- ポートフォリオとしての活用




-- シンプルなギター耳コピクイズアプリ データベース設計
-- Spring Boot + React用（初心者向け）

-- 1. 音声ファイル管理テーブル（メインテーブル）
CREATE TABLE audio_files (
    id BIGSERIAL PRIMARY KEY,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    chord_name VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT uk_file_path UNIQUE (file_path)
);

ALTER TABLE audio_files 
ADD COLUMN is_progression BOOLEAN DEFAULT FALSE;

-- コメント追加
COMMENT ON TABLE audio_files IS '音声ファイル管理テーブル';
COMMENT ON COLUMN audio_files.file_name IS '音声ファイル名';
COMMENT ON COLUMN audio_files.file_path IS 'ファイルパス（/audio/C_major.mp3など）';
COMMENT ON COLUMN audio_files.chord_name IS 'コード名（正解）';

-- 2. クイズ履歴テーブル（シンプル版）
CREATE TABLE quiz_history (
    id BIGSERIAL PRIMARY KEY,
    audio_file_id BIGINT NOT NULL,
    correct_answer VARCHAR(50) NOT NULL,
    user_answer VARCHAR(50),
    is_correct BOOLEAN,
    answered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_audio_file FOREIGN KEY (audio_file_id) REFERENCES audio_files(id)
);

-- コメント追加
COMMENT ON TABLE quiz_history IS 'クイズ履歴テーブル';
COMMENT ON COLUMN quiz_history.correct_answer IS '正解';
COMMENT ON COLUMN quiz_history.user_answer IS 'ユーザーの回答';
COMMENT ON COLUMN quiz_history.is_correct IS '正解かどうか';

-- インデックス作成（PostgreSQL用）
CREATE INDEX idx_audio_files_chord_name ON audio_files(chord_name);
CREATE INDEX idx_quiz_history_audio_file_id ON quiz_history(audio_file_id);
CREATE INDEX idx_quiz_history_answered_at ON quiz_history(answered_at);

-- サンプルデータ（テスト用）
INSERT INTO audio_files (file_name, file_path, chord_name) VALUES
('C_major.mp3', '/audio/C_major.mp3', 'C'),
('G_major.mp3', '/audio/G_major.mp3', 'G'),
('Am_minor.mp3', '/audio/Am_minor.mp3', 'Am'),
('F_major.mp3', '/audio/F_major.mp3', 'F'),
('Dm_minor.mp3', '/audio/Dm_minor.mp3', 'Dm'),
('Em_minor.mp3', '/audio/Em_minor.mp3', 'Em');

-- 確認用クエリ
-- 全音声ファイル確認
SELECT * FROM audio_files;

-- ランダム取得テスト（PostgreSQL用）
SELECT * FROM audio_files ORDER BY RANDOM() LIMIT 1;