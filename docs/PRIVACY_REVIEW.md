# PicTrail Privacy Review Draft

Last updated: 2026-07-20

対象: PicTrail v1.0 (2) / Bundle Identifier `com.kokiyamada.PicTrail`

この文書は、App Store本番公開前の `GL-025` / `GL-026` / `GL-027` / `GL-028` の確認メモです。`GL-025` / `GL-026` の文言修正、`GL-027 / ASC-005` のApp Privacy回答、`GL-028 / ASC-006` のPrivacy Policy URL準備は完了済みです。

## Published Links / App Privacy

- Privacy Policy URL: `https://kyamada1928.github.io/pictrail-legal/privacy.html`
- Support URL: `https://kyamada1928.github.io/pictrail-legal/support.html`
- App Privacy: データの収集なし
- App Store Review submission: `1.0 (1)` で完了後、Guideline 5.1.1(iv) 指摘あり
- Current phase: 写真権限前ボタン文言修正済み / Build `1.0 (2)` 再提出準備

## Current Implementation Assumptions

- ログインなし
- サーバー同期なし
- クラウド保存なし
- 現行版では広告SDK未導入
- 現行版ではIAP / StoreKit未導入
- 写真本体のアップロードなし
- 写真本体の外部保存なし
- 写真の撮影位置情報は地図表示のために利用する
- 現在地は地図を現在地付近へ移動するために利用する
- 全件スキャンでは地図表示用メタデータのみ端末内に保存する
- 保存メタデータ: `assetLocalIdentifier`, `creationDate`, `latitude`, `longitude`, `mediaType`, `lastIndexedAt`

## Checked Files

- `MapAlbum/Info.plist`
- `MapAlbum/Views/OnboardingView.swift`
- `MapAlbum/Views/PhotoLoadModeSettingsView.swift`
- `MapAlbum/Views/MapScreen.swift`
- `MapAlbum/Views/FullScanProgressView.swift`
- `MapAlbum/Views/ScanAdView.swift`
- `MapAlbum/Views/CurrentLocationButtonView.swift`
- `MapAlbum/Services/LocationService.swift`
- `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- `MapAlbum/Services/PhotoLibraryService.swift`
- `MapAlbum/Services/PhotoIndexStore.swift`
- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

## Current Info.plist Usage Descriptions

`NSPhotoLibraryUsageDescription`:

```text
写真に保存されている撮影場所をもとに、写真を地図上に表示するために使用します。写真や位置情報は端末内で処理され、写真本体は保存・送信されません。
```

Assessment:

- 実際の用途と一致している。
- 写真本体を保存・送信しないことを明記済み。

`NSLocationWhenInUseUsageDescription`:

```text
地図を現在地付近へ移動し、周辺の写真を見つけやすくするために使用します。現在地は端末内でのみ使用され、サーバーには送信されません。
```

Assessment:

- 実際の用途と一致している。
- 現在地は地図を現在地付近へ移動するために利用し、サーバーへ送信しないことを明記済み。

Other privacy usage descriptions:

- `NSPhotoLibraryUsageDescription`
- `NSLocationWhenInUseUsageDescription`
- その他の privacy usage description は現時点で確認なし。

## In-App Privacy Wording Findings

Good:

- Onboarding: 写真の撮影場所を地図表示に使うことを説明している。
- Onboarding: 写真や位置情報は端末内で処理され、サーバー送信しないと説明している。
- Settings: 全件スキャンはOSの写真アクセス許可とは別のPicTrail内の読み込み設定だと説明している。
- Settings: 写真本体は保存しないと説明している。
- Limited Photos: 選択されている写真だけを表示していると説明している。
- Full Scan progress: 写真は端末内で処理され、アップロードされず、地図表示に必要なメタデータだけ保存すると説明している。

Resolved:

```text
現在地は、地図を現在地付近へ移動するために使用し、サーバーには送信しません。
```

- `OnboardingView.swift` の `現在地は取得しません。` は上記文言へ修正済み。
- 現在地ボタンの実装内容と矛盾しない。

App Review 5.1.1(iv) rejection fix:

- 修正前ボタン: `写真へのアクセスを許可する`
- 修正後ボタン: `続ける`
- 権限リクエスト前のカスタム画面では、写真ライブラリの利用目的、写真本体を保存/アップロードしないこと、次のiOS標準画面でアクセス範囲を選べることを説明する。
- ユーザーに権限許可を直接促すボタン文言は使わない。

## Limited Photo Access / Full Scan Separation

Current wording is mostly clear:

- Limited Photo Access: OSの写真アクセス許可で選択されている写真だけが表示対象。
- Full Scan: PicTrail内の読み込み設定で、写真ライブラリ全体を端末内でスキャンするモード。

Keep this distinction:

- Limited Photos はOS権限の状態。
- 全件スキャンはアプリ内の読み込みモード。
- 全件スキャンは写真本体を保存せず、地図表示用メタデータのみ端末内保存。

## App Privacy Draft

現行版の回答方針:

- 外部サーバー送信: 現行実装上は確認なし。
- 第三者SDKへの送信: 現行版では広告SDK未導入、IAP/StoreKit未導入。
- 写真本体: 端末内で表示に利用。保存/アップロードしない。
- 写真の撮影位置情報: 地図表示、クラスタリング、一覧/詳細表示のため端末内で利用。
- 現在地: 現在地ボタン使用時に地図を現在地付近へ移動するため端末内で利用。
- 全件スキャンメタデータ: 地図表示のため端末内に保存。外部送信しない方針。

Submitted App Privacy position:

- 現行版はApp Store Connectで `データの収集なし` として回答/公開済み。
- 広告SDK導入後は、SDKが収集するデータに応じてApp Privacy回答が変わる可能性が高い。

現行版で特に確認する項目:

- Analytics SDK等が入っていないこと。
- 広告SDKが入っていないこと。
- サーバー通信がないこと。
- 写真本体、撮影位置情報、現在地、写真メタデータを外部送信していないこと。

## Privacy Policy Draft

Privacy PolicyはGitHub Pagesで公開済みです。

- URL: `https://kyamada1928.github.io/pictrail-legal/privacy.html`

以下はドラフト履歴です。

```text
PicTrail プライバシーポリシー

PicTrail（以下「本アプリ」）は、写真ライブラリ内の撮影場所付き写真を地図上で見返すためのアプリです。

1. 開発者
開発者: 未確認
問い合わせ先: 未確認

2. 取得・利用する情報
本アプリは、ユーザーが許可した写真ライブラリ内の写真情報を利用します。
写真に含まれる撮影位置情報は、写真を地図上に表示するために利用します。
現在地は、ユーザーが現在地ボタンを使用したときに、地図を現在地付近へ移動するために利用します。

3. 写真ライブラリの利用目的
写真ライブラリへのアクセスは、撮影場所付き写真を取得し、地図、写真一覧、写真詳細に表示するために利用します。
Limited Photo Accessを使用している場合、本アプリはユーザーが選択した写真のみを表示対象とします。

4. 端末内処理
写真および位置情報は端末内で処理されます。
本アプリは写真本体を外部サーバーへアップロードしません。
本アプリは写真本体を外部に保存しません。

5. 全件スキャンで保存する情報
全件スキャンでは、地図表示に必要なメタデータのみを端末内に保存します。
保存される可能性がある情報には、写真のローカル識別子、撮影日時、緯度、経度、メディア種別、最終インデックス日時が含まれます。
写真本体は保存されません。

6. 第三者提供
現行版では、本アプリは写真本体、写真の撮影位置情報、現在地、写真メタデータを第三者へ提供しません。

7. 広告SDKについて
現行版では広告SDKを導入していません。
将来、無料版の全件スキャン利用時または全件スキャン画面周辺に広告を表示するため、広告SDKを導入する場合があります。
広告SDKを導入する場合、本ポリシーおよびApp Store ConnectのApp Privacy回答を更新します。
広告SDK導入時も、写真本体、写真の撮影位置情報、現在地、写真メタデータを広告SDKへ渡さない方針です。

8. IAP / StoreKitについて
現行版ではIAP / StoreKitを導入していません。
将来、広告非表示の買い切り等を検討する場合があります。

9. お問い合わせ
本ポリシーに関するお問い合わせ先: 未確認
```

## Future Ads / IAP Recheck Items

広告SDK導入時に必ず再確認すること:

- SDKが収集するデータ種別
- SDKがトラッキング/IDFA/広告測定を行うか
- ATTプロンプト要否
- App Privacy回答の更新要否
- Privacy Policy更新要否
- Apple審査/IAP/広告ポリシー
- 写真本体、写真の撮影位置情報、現在地、写真メタデータを広告SDKへ渡していないこと
- 「広告視聴を機能解除の強制条件にする」設計の審査リスク

IAP / 買い切り広告非表示を検討する場合:

- 有料特典は「広告非表示」であり、「スキャン高速化」ではないと説明する。
- スキャン時間は写真枚数と端末状態に依存する。
- StoreKit導入範囲、復元、購入状態管理、App Privacy / Privacy Policy影響を再確認する。
