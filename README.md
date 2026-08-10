# 首都クイズ (Capital Quiz) - Flutter版

世界の国々とその首都を楽しく学ぶことができるクイズアプリです。学習状況に合わせて出題内容を最適化する機能を備えています。

## 📱 アプリの特徴

- **豊富なデータ**: 世界190カ国以上の国名、首都、豆知識、地域データを収録しています。
- **効率的な学習**:
  - **未学習問題**: まだ解いていない問題を優先的に学習できます。
  - **苦手克服**: 間違えた問題だけを繰り返し練習できる「苦手」モードを搭載。
  - **進捗管理**: 「未学習」「苦手」「正解済」の数が一目でわかります。
- **地域別クイズ**: 全世界だけでなく、アジア、ヨーロッパ、アフリカなどの地域を指定してクイズに挑戦できます。
- **単語帳機能**: 収録されている首都データを一覧で確認・復習できます。
- **快適な操作性**:
  - ダークモードに対応し、目に優しい画面構成を提供します。
  - 正解・不正解時の効果音とアニメーションによるフィードバック。
  - AdMobによる広告表示の組み込み。

## 🛠 使用技術

- **Framework**: [Flutter](https://flutter.dev/)
- **Language**: Dart
- **Database**: [sqflite](https://pub.dev/packages/sqflite) (学習進捗の永続化)
- **Ads**: [google_mobile_ads](https://pub.dev/packages/google_mobile_ads)
- **Audio**: [audioplayers](https://pub.dev/packages/audioplayers)
- **Settings**: [shared_preferences](https://pub.dev/packages/shared_preferences)

## 🚀 はじめかた

### 動作要件
- Flutter SDK: `^3.11.1` 以上

### セットアップ
1. リポジトリをクローンします。
   ```bash
   git clone https://github.com/[your-username]/capital.git
   ```
2. パッケージをインストールします。
   ```bash
   flutter pub get
   ```
3. アプリを実行します。
   ```bash
   flutter run
   ```

## 📂 プロジェクト構造

- `lib/models/`: データモデル（首都データ、判定定数など）
- `lib/screens/`: 各画面（メイン、クイズ、設定、一覧など）
- `lib/data/`: データベースヘルパー
- `lib/widgets/`: 共通コンポーネント（広告バナーなど）
- `assets/`: 画像および効果音リソース

## 📝 ライセンス

このプロジェクトは個人の学習および開発用として作成されています。
データの内容については正確性を期していますが、最新の情勢により変更されている場合があります。
