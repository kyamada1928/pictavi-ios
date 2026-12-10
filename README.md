# PicTavi — 思い出を地図でふりかえる iOS アプリ

写真ライブラリの位置情報を使って、撮った写真を地図の上に並べる iOS アプリです。App Store で配信しています（1.0 で公開し、現在は 1.1.2）。

- 写真と位置情報の処理はすべて端末内で行います。サーバー、ログイン、クラウド同期はありません。
- リポジトリ・Xcode プロジェクト・ターゲット名は開発初期の `MapAlbum` のままです（アプリ名は PicTrail → PicTavi と変わりましたが、名前の変更に伴うリスクを避けるため据え置いています）。

## 主な機能

- 写真を地図上にクラスタ表示し、写真一覧・詳細へ移動
- PhotoKit の権限状態（未決定・許可・**限定アクセス**・拒否・制限）すべてに対応。限定アクセス時は写真選択画面への導線を表示
- 写真ライブラリ全体のスキャンと、結果を JSON にキャッシュした差分更新（バックグラウンドから戻ったときの再確認、権限を外されたときのキャッシュ削除）
- 日本語・英語の2言語対応
- 1.1 からスキャン中のバナー広告（Google AdMob）と同意フォーム（UMP）

## 技術

Swift / SwiftUI、PhotoKit、PhotosUI、MapKit、iOS 17+、XCTest、Google Mobile Ads SDK

構成は `MapAlbum/` 以下に Models / Services / ViewModels / Views / Utilities を分けています。

## 開発の進め方

AI コーディングエージェント（Codex）と一緒に開発しています。作業ルールは [AGENTS.md](AGENTS.md)、流れは [docs/AI_DEV_WORKFLOW.md](docs/AI_DEV_WORKFLOW.md) にあります。

- 設計判断の記録：[DECISIONS.md](DECISIONS.md)
- 現在の状態と既知の問題：[PROJECT_STATE.md](PROJECT_STATE.md)
- 写真取得・クラスタリングの方針：[docs/PHOTO_FETCH_STRATEGY.md](docs/PHOTO_FETCH_STRATEGY.md)、[docs/PHOTO_CLUSTERING_STRATEGY.md](docs/PHOTO_CLUSTERING_STRATEGY.md)
- プライバシーの確認：[docs/PRIVACY_REVIEW.md](docs/PRIVACY_REVIEW.md)
- 実機 QA の手順：[docs/V1_1_DEVICE_QA_PROCEDURE.md](docs/V1_1_DEVICE_QA_PROCEDURE.md)

TestFlight の実機確認で見つかった起動時のハングや、限定アクセス画面でのクラッシュの原因と対処も、PROJECT_STATE.md に残しています。

## ビルドとテスト

```bash
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

単体テストは `MapAlbumTests/`（51件）にあります。
