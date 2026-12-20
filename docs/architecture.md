# アーキテクチャ・実装方式

このドキュメントでは、本アプリの基本的なアーキテクチャ、設計パターン、およびレイヤーごとの実装・コメント規約を定義します。

## 1. 基本方針（クリーンアーキテクチャ + MVVM）

- 本アプリでは **クリーンアーキテクチャ** を採用しています。
- プレゼンテーション層では **MVVM パターン** を採用し、UI とビジネスロジックを分離します。
  - 画面（`Page` / `Widget`）は状態の監視とイベント通知のみに集中させ、データ取得や加工は `ViewModel` で行います。
  - ウィジェットでは `UseCase` や `Repository` を直接扱わず、処理はすべて `ViewModel` 経由で行います（例: `MainViewModel`, `InventoryPageViewModel`, `InventoryListViewModel`, `BuyListViewModel`, `PriceHistoryViewModel`, `AddCategoryViewModel`, `EditCategoryViewModel`, `EditInventoryViewModel` など）。
- 論理処理は可能な限り `UseCase` として切り出します（例: 残り日数計算処理の `CalculateDaysLeft` ユースケース）。

## 2. 依存性注入（DI）とファクトリ構成

- ユースケースやリポジトリの初期化は共通の `DependencyFactory` で管理し、画面ごとに安定した処理を行います。
- 役割ごとに責務を明確化するため、`RepositoryFactory`・`UsecaseFactory`・`EntityFactory` を分離しています。
- 依存注入の組み合わせは `DependencyFactory` が仲介し、テスト時にも同様の構成で扱えるようにします。

## 3. ウィジェット分割とルーティング

- 画面ごとのウィジェット肥大化を防ぐため、画面内のコンポーネントを小さな `StatelessWidget` / `StatefulWidget` として切り出し、`lib/widgets` 配下に配置します（例: `InventoryCard`, `PredictionCard`, `SaleItemCard`）。
- 画面ファイルも役割ごとに分割します（例: `lib/home_page.dart`, `lib/inventory_page.dart`）。
- 画面遷移が複雑になった場合は、Navigator 2.0 (Router API) を利用してルーティングを一元管理します。

## 4. プラットフォーム・ネイティブ対応

- 折りたたみ端末対応のため `androidx.window:window`（Jetpack Window Manager 1.0.0）を使用します（現在は `window-sidecar` ではなく `window` ライブラリのみで対応）。
- 広告表示機能は Android / iOS のみ対応し、`google_mobile_ads` (4.0.0 以上) を使用します。
  - `AndroidManifest.xml` と `Info.plist` に有効な AdMob App ID（テスト時はサンプル ID）を設定します。
  - `AndroidManifest.xml` を編集する際は XML 形式を崩さないよう注意し、コメントはタグの外側に記述します。

## 5. レイヤー別実装・コメント規約

コード変更時は、画面名や操作タイミングがわかるよう**日本語でコメント**を追加してください。また、クラスにメンバ変数がある場合はその名前もコメントに記載してください。

- **`entities` ディレクトリ配下**
  - クラス名やメンバ変数名をコメントしてください。
- **`repositories` ディレクトリ配下**
  - リポジトリ名とメソッドの役割をコメントしてください。
- **`services` ディレクトリ配下のストラテジー、および `util` ディレクトリ配下**
  - 詳細な処理内容をコメントしてください。
- **`usecases` ディレクトリ配下**
  - 各ユースケースの内容をコメントしてください。
- **`widgets` ディレクトリおよび各 `page` ファイル**
  - 画面名とボタンなどのイベント内容をコメントしてください。
