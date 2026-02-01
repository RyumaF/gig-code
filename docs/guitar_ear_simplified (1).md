# Guitar Ear App - 簡易版要件定義書

## 1. アプリケーション概要

**アプリ名**: GuitarEar Simple  
**技術構成**: Spring Boot (Java 17) + React + H2 Database  
**コンセプト**: ギター初心者向けコード判定クイズ  
**ターゲットユーザー**: ギター初心者  

## 2. 技術構成（簡素化版）

### 2.1 バックエンド
- **Java 17** + **Spring Boot 2.7.x**（安定版）
- **Spring Data JPA**
- **H2 Database**（ファイルベース、設定簡単）
- **Maven**
- 音声ファイルは `resources/static/audio` に配置

### 2.2 フロントエンド
- **React 18**
- **JavaScript**（TypeScriptは後回し）
- **Axios**
- **Bootstrap**（CSSフレームワークで開発速度向上）

### 2.3 デプロイ
- **Jar ファイル**での単体デプロイ
- Dockerは後のフェーズで対応

## 3. 機能要件（MVP版）

### 3.1 最小限の機能セット

#### 基本機能
- **固定5問のコードクイズ**
- **初級レベルのみ**: 4つの基本コード（C, G, Am, F）
- **2択クイズ**（4択は複雑すぎるため簡素化）
- 音声再生機能
- 基本的な正誤判定とスコア表示

#### 音声ファイル管理
- 事前に録音された音声ファイルを `resources/static/audio` に配置
- ファイル名規則: `c_major_1.mp3`, `g_major_1.mp3` など
- データベースではなくファイル名で管理

## 4. 簡素化されたアーキテクチャ

### 4.1 バックエンド構成

```
src/main/java/com/guitarear/
├── GuitarEarApplication.java
├── controller/
│   └── QuizController.java          # 1つのControllerに集約
├── service/
│   └── QuizService.java             # 1つのServiceに集約
├── model/                           # Entity不要、POJOを使用
│   ├── Quiz.java
│   ├── Answer.java
│   └── GameResult.java
└── config/
    └── WebConfig.java               # CORS設定のみ

resources/
├── static/
│   └── audio/                       # 音声ファイル配置
│       ├── c_major_1.mp3
│       ├── g_major_1.mp3
│       ├── a_minor_1.mp3
│       └── f_major_1.mp3
└── data/
    └── quiz-data.json              # クイズデータをJSONで管理
```

### 4.2 フロントエンド構成

```
src/
├── App.js
├── components/
│   ├── QuizGame.js                 # メインのクイズ画面
│   ├── AudioPlayer.js              # 音声再生コンポーネント
│   └── ResultScreen.js             # 結果表示画面
├── services/
│   └── api.js                      # API通信
└── utils/
    └── constants.js                # 定数定義
```

## 5. 簡素化されたデータモデル

### 5.1 JSONベースのデータ管理

#### quiz-data.json
```json
{
  "quizzes": [
    {
      "id": 1,
      "audioFile": "c_major_1.mp3",
      "correctAnswer": "C",
      "choices": ["C", "G"]
    },
    {
      "id": 2,
      "audioFile": "g_major_1.mp3",
      "correctAnswer": "G",
      "choices": ["G", "Am"]
    },
    {
      "id": 3,
      "audioFile": "a_minor_1.mp3",
      "correctAnswer": "Am",
      "choices": ["Am", "F"]
    },
    {
      "id": 4,
      "audioFile": "f_major_1.mp3",
      "correctAnswer": "F",
      "choices": ["F", "C"]
    },
    {
      "id": 5,
      "audioFile": "c_major_2.mp3",
      "correctAnswer": "C",
      "choices": ["C", "Am"]
    }
  ]
}
```

### 5.2 Java POJOクラス

```java
public class Quiz {
    private int id;
    private String audioFile;
    private String correctAnswer;
    private List<String> choices;
    // getter/setter
}

public class GameResult {
    private int score;
    private int totalQuestions;
    private List<Answer> answers;
    // getter/setter
}

public class Answer {
    private int questionId;
    private String userAnswer;
    private String correctAnswer;
    private boolean isCorrect;
    // getter/setter
}
```

## 6. API設計（簡素化版）

### 6.1 RESTエンドポイント

```
GET  /api/quiz/start          # クイズ開始（全問題取得）
POST /api/quiz/submit         # 全回答送信
GET  /audio/{filename}        # 音声ファイル取得（Spring Bootの静的リソース機能使用）
```

### 6.2 APIレスポンス例

#### クイズ開始レスポンス
```json
{
  "quizzes": [
    {
      "id": 1,
      "audioPath": "/audio/c_major_1.mp3",
      "choices": ["C", "G"]
    },
    {
      "id": 2,
      "audioPath": "/audio/g_major_1.mp3", 
      "choices": ["G", "Am"]
    }
  ]
}
```

#### 回答送信リクエスト
```json
{
  "answers": [
    {"questionId": 1, "answer": "C"},
    {"questionId": 2, "answer": "G"},
    {"questionId": 3, "answer": "Am"},
    {"questionId": 4, "answer": "F"},
    {"questionId": 5, "answer": "C"}
  ]
}
```

#### 結果レスポンス
```json
{
  "score": 4,
  "totalQuestions": 5,
  "accuracyRate": 80.0,
  "results": [
    {"questionId": 1, "userAnswer": "C", "correctAnswer": "C", "isCorrect": true},
    {"questionId": 2, "userAnswer": "Am", "correctAnswer": "G", "isCorrect": false}
  ]
}
```

## 7. 開発スケジュール（4週間）

### 7.1 Week 1: プロジェクト設定・バックエンド基盤
- Spring Boot プロジェクト作成
- H2データベース設定
- 音声ファイル配置とアクセステスト
- 基本的なREST API実装

### 7.2 Week 2: バックエンドAPI実装
- QuizController実装
- QuizService実装
- JSON読み込み機能実装
- Postmanでのテスト

### 7.3 Week 3: フロントエンド実装
- Reactプロジェクト作成
- Bootstrap組み込み
- QuizGameコンポーネント実装
- AudioPlayerコンポーネント実装

### 7.4 Week 4: 統合・テスト・仕上げ
- フロント・バック統合
- ゲームフロー全体テスト
- UI調整
- デプロイ準備

## 8. 実装時のポイント

### 8.1 開発を簡単にする工夫

#### バックエンド
- H2コンソールを有効化してデータ確認を簡単に
- `@CrossOrigin` アノテーションでCORS問題を解決
- エラーハンドリングは最小限（GlobalExceptionHandlerは後回し）

#### フロントエンド
- `useState` と `useEffect` のみでシンプルに実装
- 状態管理ライブラリ（Redux等）は使用しない
- CSS フレームワークでデザイン工数削減

### 8.2 開発時の注意点

1. **音声ファイル**
   - 容量は小さく（1MB以下）
   - フォーマットは汎用的な MP3
   - 長さは10-15秒程度

2. **エラーハンドリング**
   - 最低限のtry-catch文
   - ユーザーには簡単なメッセージのみ表示

3. **テスト**
   - 手動テストメイン
   - 自動テストは後のフェーズ

## 9. 必要な事前知識・リソース

### 9.1 技術的前提知識
- **Java基礎** (1-2年の経験)
- **Spring Boot入門レベル**
- **React基礎** (Hooks使用経験)
- **REST API** の基本概念
- **JSON** の基本操作

### 9.2 学習リソース
- Spring Boot公式ガイド
- React公式チュートリアル
- MDN Web Docs（JavaScript/Web API）

## 10. 完成後の発展可能性

### 10.1 次のステップ（追加機能）
1. より複雑なデータベース設計（PostgreSQLへの移行）
2. より多くのコード追加
3. 4択クイズへの拡張
4. ユーザー認証機能
5. 結果保存・履歴機能
6. 統計機能（正答率分析など）

### 10.2 技術的発展
1. TypeScript化
2. テスト実装
3. Docker化
4. CI/CD導入
5. クラウドデプロイ

この簡易版は、エンジニア歴2-3年の方でも**1ヶ月程度で完成**させることができ、Spring Boot + Reactの基本的な連携を学ぶのに最適な規模です。