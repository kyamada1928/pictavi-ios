# PicTavi（ピクタビ）

**iPhone の写真を、撮った場所ごとに地図の上に並べて見られるアプリ**です。旅行の写真を地図でふりかえる　といった使い方を想定しています。App Storeにて配信中。

## 機能

- 写真の位置情報を読み取り地図上にまとめて表示する
- 地図上に配置された写真をタップするとそこで撮った写真の詳細を見られる
- 写真ライブラリに存在する写真全件をスキャンする（デフォルトは1000件）
- 日本語と英語に対応

## プライバシー

写真と位置情報はiPhoneの中だけで使用します。サーバーへの送信などはありません。写真へのアクセスを取り消すと保存したデータも消えます。

## 技術

Swift / SwiftUI、PhotoKit、MapKit、iOS 17 以降、XCTest。1.1 から広告（Google AdMob）と広告の同意画面を入れています。

## 開発のしかた

AI（Codex）と一緒に開発しています。AI への作業ルールは [AGENTS.md](AGENTS.md) にあり毎回の作業ログや判断を残しています。

- 現在の状態と既知の問題：[PROJECT_STATE.md](PROJECT_STATE.md)
- 判断の記録：[DECISIONS.md](DECISIONS.md)
- 写真の読み込み方・まとめ方：[docs/PHOTO_FETCH_STRATEGY.md](docs/PHOTO_FETCH_STRATEGY.md)、[docs/PHOTO_CLUSTERING_STRATEGY.md](docs/PHOTO_CLUSTERING_STRATEGY.md)

実機テスト（TestFlight）で見つかった「起動時に固まる」「写真選択画面で落ちる」などの不具合の原因と修正方針もPROJECT_STATE.md に記載しています。

## ビルドとテスト

```bash
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```
