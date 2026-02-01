# Guitar Ear App 改訂版要件定義書

## 1. アプリケーション概要

**アプリ名**: GuitarEar  
**技術構成**: Spring Boot (Java 21) + React + PostgreSQL  
**コンセプト**: ギター初心者向けコード・コード進行判定ゲーム  
**ターゲットユーザー**: ギター初心者、耳コピを始めたい人  

## 2. 技術構成

### 2.1 バックエンド
- **Java 21** + **Spring Boot 3.2+**
- **Spring Data JPA**
- **PostgreSQL** (本番) / **H2** (開発)
- **Maven**
- **Docker** + **docker-compose**

### 2.2 フロントエンド
- **React 18+**
- **TypeScript**
- **Axios** (HTTP クライアント)
- **React Router** (ルーティング)
- **CSS Modules** または **Tailwind CSS**

### 2.3 API設計
- **RESTful API**
- **JSON形式**でのデータ交換
- Spring Boot の `@RestController` 使用

## 3. 機能要件

### 3.1 第1段階 - 基本コードクイズ (2ヶ月)

#### 基本機能
- 難易度別コードクイズ
  - **初級**: 4つの基本コード (C, G, Am, F)
  - **中級**: 8つのコード追加
  - **上級**: 12個の基本コード
- 4択クイズ形式
- 問題数選択 (5問、10問、15問)
- 音声再生機能
- リアルタイムスコア表示
- 最終結果表示

#### API エンドポイント設計
```
GET /api/difficulties          # 難易度一覧取得
POST /api/game/start          # ゲーム開始
GET /api/game/{sessionId}     # ゲーム状態取得
POST /api/game/{sessionId}/answer  # 回答送信
GET /api/audio/{fileId}       # 音声ファイル取得
```

### 3.2 第2段階 - コード進行クイズ追加 (1ヶ月)

#### 追加機能
- コード進行クイズモード
- 基本的なコード進行パターン
  - 1645進行 (C-Am-F-G)
  - 4536進行 (F-G-Em-Am)
  - その他ポピュラーな進行
- クイズタイプ選択（単一コード / コード進行）

### 3.3 第3段階 - 機能拡張 (1ヶ月)

#### 拡張機能
- 統計機能（正答率、平均回答時間）
- ゲーム履歴保存
- レスポンシブデザイン対応
- UI/UX改善

## 4. アーキテクチャ設計

### 4.1 バックエンド構成

```
src/main/java/com/guitarear/
├── GuitarEarApplication.java
├── controller/           # REST Controller層
│   ├── GameController.java
│   ├── AudioController.java
│   └── MasterDataController.java
├── service/             # サービス層
│   ├── GameService.java
│   ├── AudioService.java
│   └── QuizService.java
├── repository/          # JPA Repository層
│   ├── GameSessionRepository.java
│   ├── QuizResultRepository.java
│   ├── AudioFileRepository.java
│   └── ChordRepository.java
├── entity/              # JPA Entity
│   ├── GameSession.java
│   ├── QuizResult.java
│   ├── AudioFile.java
│   ├── Chord.java
│   └── Difficulty.java
├── dto/                # Data Transfer Object
│   ├── request/
│   └── response/
└── config/             # 設定クラス
    └── WebConfig.java
```

### 4.2 フロントエンド構成

```
src/
├── App.tsx
├── components/          # 共通コンポーネント
│   ├── common/
│   ├── game/
│   └── ui/
├── pages/              # ページコンポーネント
│   ├── HomePage.tsx
│   ├── GamePage.tsx
│   └── ResultPage.tsx
├── hooks/              # カスタムフック
│   ├── useGame.ts
│   └── useAudio.ts
├── services/           # API通信
│   └── api.ts
├── types/              # TypeScript型定義
│   └── index.ts
└── utils/              # ユーティリティ
    └── audioUtils.ts
```

## 5. データモデル設計

### 5.1 主要エンティティ

#### GameSession
```java
@Entity
public class GameSession {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String sessionKey;
    private Integer totalQuestions;
    private Integer currentQuestionNumber;
    private Integer correctAnswers;
    private GameStatus status;
    private LocalDateTime startedAt;
    
    @ManyToOne
    private QuizType quizType;
    
    @ManyToOne
    private Difficulty difficulty;
    
    @OneToMany(mappedBy = "gameSession", cascade = CascadeType.ALL)
    private List<QuizResult> results;
}
```

#### AudioFile
```java
@Entity
public class AudioFile {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String fileName;
    private String filePath;
    private BigDecimal durationSeconds;
    
    @ManyToOne
    private QuizType quizType;
    
    @ManyToOne
    private Difficulty difficulty;
    
    @ManyToOne
    private Chord chord; // 単一コード用
    
    @ManyToOne
    private ChordProgression chordProgression; // コード進行用
}
```

### 5.2 API レスポンス例

#### ゲーム開始レスポンス
```json
{
  "sessionId": "session_1699123456",
  "mode": "BASIC",
  "totalQuestions": 10,
  "currentQuestion": {
    "questionNumber": 1,
    "audioFileId": 123,
    "audioPath": "/api/audio/123",
    "choices": [
      {"type": "MAJOR", "display": "メジャーコード", "symbol": ""},
      {"type": "MINOR", "display": "マイナーコード", "symbol": "m"},
      {"type": "MINOR_SEVENTH", "display": "マイナー7th", "symbol": "m7"},
      {"type": "MINOR_SEVENTH_FLAT5", "display": "マイナー7♭5", "symbol": "m7♭5"},
      {"type": "DOMINANT_SEVENTH", "display": "7thコード", "symbol": "7"}
    ]
  }
}
```

#### 回答送信リクエスト/レスポンス
```json
// Request
{
  "answer": "MINOR_SEVENTH",
  "responseTimeMs": 3500
}

// Response
{
  "isCorrect": true,
  "correctAnswer": {
    "type": "MINOR_SEVENTH",
    "display": "マイナー7th", 
    "symbol": "m7"
  },
  "currentScore": {
    "correct": 1,
    "total": 1,
    "accuracyRate": 100.0
  },
  "nextQuestion": {
    "questionNumber": 2,
    "audioFileId": 124,
    "audioPath": "/api/audio/124",
    "choices": [...]
  }
}
```

## 6. 開発スケジュール

### 6.1 第1段階（2ヶ月）

#### Week 1-2: プロジェクト設定・環境構築
- Spring Boot + React プロジェクト作成
- データベース設計・作成
- Docker環境構築
- CI/CD基盤構築

#### Week 3-4: バックエンドAPI実装
- Master Data API実装
- Game Session管理API実装
- Audio File管理API実装
- 基本的なCRUD操作

#### Week 5-6: フロントエンド基本実装
- React プロジェクト構築
- 基本コンポーネント作成
- API通信実装
- 音声再生機能実装

#### Week 7-8: 統合・テスト・デバッグ
- フロント・バック統合テスト
- ゲームフロー全体テスト
- UI/UX調整
- デプロイメント

### 6.2 第2段階（1ヶ月）
- コード進行機能追加
- 新しいクイズタイプ対応
- データベーススキーマ拡張

### 6.3 第3段階（1ヶ月）
- 統計・履歴機能
- UI/UX改善
- パフォーマンス最適化

## 7. 非機能要件

### 7.1 パフォーマンス
- 音声ファイル読み込み時間: 3秒以内
- API レスポンス時間: 500ms以内
- 同時接続ユーザー数: 100人（初期）

### 7.2 可用性
- アプリケーション稼働率: 99%以上
- Docker化によるポータビリティ確保

### 7.3 セキュリティ
- SQLインジェクション対策
- XSS対策（React標準対応）
- CORS設定

## 8. デプロイメント戦略

### 8.1 開発環境
```yaml
# docker-compose.dev.yml
version: '3.8'
services:
  db:
    image: postgres:15
    environment:
      POSTGRES_DB: guitarear_dev
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: devpass
    ports:
      - "5432:5432"
  
  backend:
    build: ./backend
    ports:
      - "8080:8080"
    depends_on:
      - db
    environment:
      SPRING_PROFILES_ACTIVE: dev
  
  frontend:
    build: ./frontend
    ports:
      - "3000:3000"
    volumes:
      - ./frontend:/app
      - /app/node_modules
```

### 8.2 本番環境
- **AWS/GCP** または **Heroku** でのデプロイ
- **Docker Container** としてデプロイ
- **PostgreSQL** (AWS RDS/Cloud SQL)

## 9. 学習効果・成果物

### 9.1 技術的学習効果
- **Spring Boot 3.x** の最新機能活用
- **React 18+** の現代的な開発手法
- **RESTful API** 設計・実装
- **JPA/Hibernate** によるORM操作
- **Docker** によるコンテナ化技術
- **TypeScript** による型安全なフロントエンド開発

### 9.2 成果物
- 完動するWebアプリケーション
- GitHubでのソースコード公開
- 技術記事（開発プロセス）
- ポートフォリオ素材

## 10. 将来の拡張計画

### 10.1 短期拡張（3-6ヶ月）
- より多くのコード進行パターン
- ユーザー認証・登録機能
- ソーシャルログイン連携

### 10.2 中期拡張（6-12ヶ月）  
- リアルタイムランキング
- ユーザー投稿機能（音声アップロード）
- モバイルアプリ対応（React Native）
- 機械学習による音声解析機能

### 10.3 長期拡張（1年以上）
- マルチプレイヤー対戦機能
- 楽器別対応（ピアノ、ベース等）
- AI による個別学習プラン提案