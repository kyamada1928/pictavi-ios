# PicTavi（ピクタビ）

**iPhone の写真を、撮った場所ごとに地図の上に並べて見られるアプリ**です。旅行の写真を地図でふりかえる、といった使い方を想定しています。App Store で配信しています（現在 1.1.2）。

## できること

- 写真の位置情報を読み取り、地図の上にまとめて表示する
- 地図の場所をタップすると、そこで撮った写真の一覧と詳細を見られる
- 「選択した写真だけ許可」の状態でも使える（写真を追加で選ぶ画面に案内する）
- 写真ライブラリ全体を一度スキャンして保存し、次からは変わった分だけ読み込む
- 日本語と英語に対応

## プライバシー

写真と位置情報は iPhone の中だけで処理します。サーバーへの送信、ログイン、クラウド同期はありません。写真へのアクセスを取り消すと、保存したデータも消します。

## 技術

Swift / SwiftUI、PhotoKit、MapKit、iOS 17 以降、XCTest。1.1 から広告（Google AdMob）と、広告の同意画面を入れています。

## 開発のしかた

AI（Codex）と一緒に開発しています。AI への作業ルールは [AGENTS.md](AGENTS.md) にあり、毎回の作業記録や判断を残しています。

- 現在の状態と既知の問題：[PROJECT_STATE.md](PROJECT_STATE.md)
- 判断の記録：[DECISIONS.md](DECISIONS.md)
- 写真の読み込み方・まとめ方：[docs/PHOTO_FETCH_STRATEGY.md](docs/PHOTO_FETCH_STRATEGY.md)、[docs/PHOTO_CLUSTERING_STRATEGY.md](docs/PHOTO_CLUSTERING_STRATEGY.md)

実機テスト（TestFlight）で見つかった「起動時に固まる」「写真選択画面で落ちる」問題の原因と直し方も、PROJECT_STATE.md に書いています。

## ビルドとテスト

```bash
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

テストは51件です（`MapAlbumTests/`）。Xcode のプロジェクト名は開発初期の `MapAlbum` のままです。
