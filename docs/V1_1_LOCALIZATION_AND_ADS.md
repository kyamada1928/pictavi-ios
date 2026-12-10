# PicTrail 1.1: 日英対応と全件スキャン広告（実装・検証・申告の整理）

作成日: 2026-11-13
ブランチ: `feature/v1.1`（起点 `a822c31` = 実機QA済みの 1.0.1 (5)）
状態: 実装済み。2026-11-13 に、提出用ビルド（Release）へ本番の AdMob ID を設定した。**AdMob アカウントの承認待ち**（§10）

## 1. 日本語・英語対応

### 1.1 仕組み

- String Catalog
  - `MapAlbum/Localizable.xcstrings`: 元の言語は ja。80キーすべてに en 訳がある。
  - `MapAlbum/InfoPlist.xcstrings`: 写真・位置情報の権限説明の ja / en。
- 表示言語は iOS の優先言語、または iOS 設定アプリの「アプリ別の言語」に従う。アプリ独自の言語設定は持たない。
- 優先言語に ja も en も無い場合は英語になる（`CFBundleDevelopmentRegion = en`）。フランス語のシミュレーターで、英語で表示されることを確認済み。
- 設定タブの「言語」に現在の表示言語を表示し、タップすると iOS の設定アプリ（PicTrail のページ）を開く。
- 日付・数値: `formatted()` と `String(localized:)` は表示言語の書式に従う（例: `1,000+`、英語の日時表記）。
- 英語の複数形: `%lld枚` と `%lld枚の写真` は one / other を使い分ける。整形済みの文字列を差し込む箇所は、複数形にならない言い回しにした。
- 文言をキーにした箇所の修正: Onboarding の三項演算子、`InfoRow`・`ModeOptionView`・`DetailRow` の引数、ViewModel のエラー文言、`PhotoLoadMode`、`LocationService`。

### 1.2 テスト

- `LocalizationTests`（5件）:
  - ja と en を同梱していること
  - 対応外の言語のときは英語になること
  - ja のキーすべてに en 訳があること
  - en に日本語が残っていないこと
  - 権限説明が ja / en の両方にあること
- シミュレーターの UI 確認（en / fr / ja）: 地図、写真一覧、設定、全件スキャンの各画面がその言語で表示されることを確認した。

## 2. 全件スキャンの進捗画面の AdMob バナー

### 2.1 実装

- SDK: Google Mobile Ads **13.11.0**（SPM で exact 指定）。依存として UMP 3.1.0 も入る。どちらも `Package.resolved` でリビジョンを固定している。
  - 13.12.0 はリリースから2週間たっていないので採用していない。
- 広告を出す場所は全件スキャンの進捗画面（`ScanAdView` → `FullScanProgressView`）の **320×50 バナー1枠だけ**。
- SDK を `MobileAds.shared.start()` で起動するのは、進捗画面が初めて広告を必要としたときだけ。
- `publisherPrivacyPersonalizationState = .disabled` で、非パーソナライズ広告に限定している。
- 広告リクエストは `Request()` のみ。キーワード、コンテンツURL、位置情報は付けない。**写真、撮影位置、現在地、写真のメタデータを SDK に渡すコードは無い**（SDK の型を使っているのは `ScanAdView.swift` だけ）。
- 読み込みに失敗したら広告枠を消す。読み込み中は透明。スキャン処理（`PhotoMapViewModel`）は広告をまったく参照しないので、広告が出なくてもスキャンは完了する。
- Info.plist:
  - `GADApplicationIdentifier = $(GAD_APPLICATION_IDENTIFIER)`
  - `PicTrailFullScanBannerAdUnitID = $(PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID)`
  - `SKAdNetworkItems`（Google 公式の50件）
  - `GADDelayAppMeasurementInit = true`
- ビルド設定（Debug / Release とも、現在は **Google のサンプルID**）:
  - `GAD_APPLICATION_IDENTIFIER = ca-app-pub-3940256099942544~1458002511`
  - `PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID = ca-app-pub-3940256099942544/2934735716`

### 2.2 検証（シミュレーター、iOS 27.2）

| 項目 | 結果 |
|---|---|
| 進捗画面にテストバナー（「Advertisement」ラベルと Test mode）が表示される | OK（en / ja） |
| 大量の写真（29,206枚）の全件スキャン | 広告の初回読み込みより先にスキャンが終わり、広告は表示されないままスキャンが完了した（スキャンは広告を待たない） |
| ATT ダイアログ | 一度も出ない（`NSUserTrackingUsageDescription` なし。アプリからも SDK からも ATT の要求なし） |
| 起動から地図表示まで（スキャンなしで25秒） | SDK は `www.google.com` の到達性の監視（DNS 解決）だけを行う。**接続の確立とデータ送信は0件** |
| ユニットテスト | 全36件成功（`AdsConfigurationTests` 3件: ATT 未宣言、ID 設定、SKAdNetwork） |

### 2.3 実機での確認（iPhone17,3 / iOS 27.2.1、QA 版 `com.kokiyamada.PicTrail.v11qa`）

- 2026-11-13: 全件スキャンの進捗画面に**テストバナーが表示されることを確認（PASS、ユーザーが目視）**。QA 版は、スクラッチのコピーで進捗画面の最低表示時間を10秒にしている（製品のコードには入れていない）。
- 表示言語の切り替え: iPhone の「優先する言語」が日本語だけだと、iOS がアプリ別の「言語」の項目を表示しない。英語を追加したうえで、再確認が必要。

注意: 写真が少ないとスキャンは数秒で終わるため、広告が表示される前に画面が閉じることが多い。収益を優先するなら、表示時間や SDK を起動するタイミングを見直す必要がある（今はプライバシーを優先し、進捗画面を開くまで起動しない）。

## 3. ATT なし構成、地域ごとの同意要件、App Privacy、ポリシー

### 3.1 ATT を出さない構成（検証済み）

- アプリは `ATTrackingManager.requestTrackingAuthorization` を呼ばない。`NSUserTrackingUsageDescription` も持たない（テストで担保）。
- ATT が未許可なので IDFA は取得できない。SDK は IDFV などのアプリ単位の識別子と、非パーソナライズの文脈広告を使う。
- 自アプリの Privacy Manifest は `NSPrivacyTracking = false` のまま。

### 3.2 配信地域ごとの同意要件（要判断）

| 地域 | 要件 | 推奨 |
|---|---|---|
| 日本 | 個人情報保護法。電気通信事業法の外部送信規律は、事業の形態によっては対象になる | ポリシーに外部送信（送信先、送信される情報、目的）を明記する（下の改訂案に含めた） |
| EEA・英国・スイス | Google の EU ユーザーの同意ポリシーにより、**Google 認定の CMP（UMP）で同意を取る必要がある**。同意が無い場合、配信される広告は限定的になるか、配信されない | 1.1 で日本以外にも配信するなら UMP の同意フローを実装する（UMP は導入済みで、未実装なのは呼び出し部分）。実装しないなら、この地域を配信対象から外す |
| 米国の一部の州（CCPA/CPRA など） | 非パーソナライズで ATT なしなら「販売・共有」にあたる可能性は低い。ただし州法向けのメッセージ（UMP）を出すかは判断が必要 | AdMob の「米国の州の規制」の設定を確認する |
| その他（ブラジルなど） | 各国の個人情報保護法に沿ってポリシーに記載する | ポリシーに一般的な記載をする |

### 3.3 App Privacy の申告案（「データの収集なし」から変更が必要）

根拠: Google Mobile Ads 13.11.0 に同梱の `PrivacyInfo.xcprivacy` と、Google の「Data disclosure」ページ。

| Apple の分類 | データ | ユーザーとの紐付け | トラッキング | 目的 |
|---|---|---|---|---|
| 位置情報 | おおよその位置情報（IP から推定） | あり | なし | サードパーティ広告、アナリティクス |
| 識別子 | デバイス ID | あり | **なし（ATT を要求しないため。※要確認）** | サードパーティ広告、アナリティクス |
| 使用状況データ | 製品の操作 | あり | なし | サードパーティ広告、アナリティクス |
| 使用状況データ | 広告データ | あり | なし | サードパーティ広告、アナリティクス |
| 診断 | クラッシュデータ | なし | なし | アナリティクス |
| 診断 | パフォーマンスデータ、その他の診断データ | なし | なし | サードパーティ広告、アナリティクス |

※ SDK の Privacy Manifest では、デバイス ID が `tracking=true` になっている（IDFA を使える場合の想定）。PicTrail は ATT を要求しないので IDFA は使われず、トラッキングにはあたらないと判断した。この点は人間の判断（DEC-20261113-002）が必要。写真、撮影位置、現在地、写真メタデータはアプリから SDK に渡していないので、申告には含まない。

### 3.4 ポリシーの改訂案

`~/workplaces/pictrail-legal` のブランチ `policy-1.1`。**2026-11-14 に main へ反映して公開した**（`6089225`。最終更新日 2026-11-14、日英。起動時の現在地の利用を追記）。

## 4. 本番広告への切り替えでユーザーが操作する項目

1. AdMob: アカウントを作り、支払いと税務情報を登録する。
2. AdMob: アプリを追加する（App Store で公開後に紐付け。iOS、PicTrail）。→ **アプリ ID**（`ca-app-pub-…~…`）
3. AdMob: 広告ユニット「バナー」を作る（例: Full scan banner）。→ **広告ユニット ID**（`ca-app-pub-…/…`）
4. 2つの ID を共有してもらう。私が Release の `GAD_APPLICATION_IDENTIFIER` と `PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID` を差し替える。Debug はサンプル ID のまま残す。
5. `app-ads.txt`: App Store Connect の「マーケティング URL / デベロッパ Web サイト」のドメインの**ルート**に置く。今の legal ページは `kyamada1928.github.io/pictrail-legal/` にあるので、`https://kyamada1928.github.io/app-ads.txt`（ユーザーサイトのリポジトリ `kyamada1928.github.io`）が必要になる。
6. AdMob → プライバシーとメッセージ: EEA・英国・スイスに配信するなら GDPR メッセージ（UMP）を作る。米国の州向けのメッセージも要否を判断する。
7. AdMob → ブロックの管理: 広告コンテンツの評価の上限（例: PG）と、センシティブなカテゴリの除外を決める。
8. App Store Connect → App のプライバシー: §3.3 の内容に更新する。
9. App Store Connect → 年齢区分: 広告があることを踏まえて回答を見直す。
10. プライバシーポリシー: `policy-1.1` を確認して公開する（1.1 のリリースに合わせる）。
11. 審査メモ: 「広告は全件スキャンの進捗画面だけに表示する。スキャンの条件ではない。ATT は使わず、非パーソナライズ広告のみ」と書く。

本番の ID に切り替えた後、開発中に本番の広告を何度もクリックしてはいけない（無効なトラフィックになる）。実機での確認は、AdMob のテストデバイスとして登録してから行う。

## 5. App Store 掲載情報の英語案

`docs/APP_STORE_METADATA_v1.1.md` を参照。

## 6. 「この範囲」の件数の修正（2026-11-13）

- 以前は、トレイに並ぶ写真の数（最大30）を「この範囲」として表示していた（v1.0 から）。そのため、写真が多いと数字が30で止まっていた。
- `LocationUtils.visiblePhotos` が、絞り込む前の範囲内の件数（`candidates.count`）も返すようにした。`PhotoMapViewModel.visiblePhotoCount` を表示する。地図の移動が止まった時に一度だけ全件を見ている既存の処理の中で数えるので、計算は増えない。
- テスト: `testVisiblePhotoCountCountsEveryPhotoInViewNotJustTheTray`（範囲内50枚に対し、トレイは30枚、件数は50）。権限を取り消すと0に戻ることも確認している。

## 7. 「PicTavi」への改名（2026-11-13）

- Bundle ID は `com.kokiyamada.PicTrail` のまま（既存アプリのアップデートとして配信）。Xcode のプロジェクト名・ターゲット名、アセットのファイル名、コード中のコメントは変えていない（ユーザーには見えないため）。
- ホーム画面の表示名: `CFBundleDisplayName = PicTavi`（日本語・英語とも）。
- 初回起動画面: アプリ名「PicTavi」、見出し「思い出を地図でふりかえる / Photo Map」、指定の説明文、「続ける / Continue」。
  - 案内カードのうち、用途と写真の選択に関する2行は説明文と重なり、旧名も含むので削除した。プライバシーに関する2行（写真本体は保存・アップロードしない、現在地はサーバーに送らない）は、権限を求める前の説明として残した。
- 旧名を新名に置き換えた、ユーザーに見える文言:
  - 起動画面のアプリ名
  - 設定タブの説明文（日英）
  - 英語のエラー文言2件
  - 英語の写真の権限説明
- 起動画面のキャッチコピーは、ユーザーの依頼で「地図で開く、あなたの写真フォルダ。」から「思い出を地図でふりかえる / Photo Map」に変えた（初回案内の見出しと掲載名にそろえた）。
- テスト:
  - `testHomeScreenNameIsPicTaviInEveryLanguage` を追加した。全38件成功。
  - UI 確認: iPhone SE（第3世代）と iPhone 17 の日本語・英語。画面内に収まること、ボタンを押す前に権限ダイアログが出ないこと、ホーム画面の名前を確認した。
- 掲載名: 日本語「PicTavi：思い出を地図でふりかえる」、英語「PicTavi: Photo Map」（`docs/APP_STORE_METADATA_v1.1.md`）。

## 8. 改名後の確認（2026-11-13）

### 8.1 プライバシー説明の精度（`325de98`）

| 文言 | 実装との照合 | 対応 |
|---|---|---|
| 写真本体は保存・アップロードされません / Photo files are never saved or uploaded. | アップロードするコードは無い。AdMob には `Request()` だけを送る。インデックスに入るのはメタデータだけで、サムネイルはメモリ上にだけ持つ | 変更なし |
| 現在地は〜サーバーには送信しません / never sent to a server | 現在地は、ボタンを押したときだけ取得する（`PhotoMapViewModel.swift:407`）。保存はせず、AdMob にも渡さない。ただし、現在地周辺の地図画像は Apple のマップサービスから取得し、測位も Apple の位置情報サービスを使う。SDK は IP からおおよその位置を推定しうる。そのため「サーバーに送らない」は、確認できた範囲より広い | 日英とも「地図の移動だけに使い、PicTavi が保存したり、開発者や広告配信事業者へ送ったりしない」に変更した。位置情報の権限説明（日英）も同じ趣旨に変更した |

### 8.2 ポリシーとサポートページの原稿

pictrail-legal のブランチ `policy-1.1`（`6942f34`、ローカルのみ・未push）:

- 「PicTavi (formerly PicTrail)」と記載した。URL は変えていない。
- 「写真の位置情報を送らない」は「開発者や広告事業者に送らない」に、より正確にした。
- 判断が必要な箇所を `[PENDING DECISION]` として、ページ上に見える形で書いた（配信地域と同意の扱い、本番の AdMob 設定）。公開日も PENDING にしてある。

### 8.3 App Store 掲載文

- 英語のサブタイトル案を「Relive trips by photo location」（30字）に変えた。掲載名「PicTavi: Photo Map」との重なりをなくすため。

### 8.4 QA 版

- `325de98` から作成した。QA 専用の変更は、Bundle ID を v11qa にすることと、進捗画面を最低10秒表示すること。表示名は製品と同じ「PicTavi」。実機に上書きインストールした。
- 最初からやり直して確認するためのスクリプト: スクラッチ領域の `qa325/reinstall_qa_fresh.sh`。QA アプリだけをアンインストールして、入れ直す。

## 9. 起動画面のキャッチコピーと、端末ログに出る名前（2026-11-13）

- 起動画面: 「地図で開く、あなたの写真フォルダ。」を「思い出を地図でふりかえる / Photo Map」に変えた。使わなくなったキーは削除した（79キー）。
- 端末のクラッシュレポートや解析データには、実行ファイル名（以前は `MapAlbum`）が出ていた。アプリターゲットを `PRODUCT_NAME = PicTavi` にし、`.app` 名、実行ファイル名、`CFBundleName` を PicTavi にした。
- 変えなかったもの:
  - Swift のモジュール名（`PRODUCT_MODULE_NAME = MapAlbum` で固定。テストの `@testable import` のため）
  - Xcode のプロジェクト名、ターゲット名、スキーム名
  - Bundle ID `com.kokiyamada.PicTrail`（既存アプリのアップデートのため変えられない。そのため、端末のログやレポートの bundleID 欄には今後も PicTrail が出る）
  - データの保存先 `Application Support/MapAlbum`（既存のデータを引き継ぐため。ログには出ない）
- テスト: `testProcessAndBundleNamesUseCurrentAppName` を追加した。全39件成功。
- 起動画面のコピーの英語: 初回案内の見出し（英語は Photo Map）とは別のキー `launch.tagline` にした。日本語は「思い出を地図でふりかえる」、英語は「Revisit your memories on a map」。SE のシミュレーターで日英とも表示を確認した。
- iPhone SE で、写真へのアクセスが無いときの案内文が英語だと1行で切れていた。`fixedSize(vertical:)` で折り返すようにし、日英とも全文が表示されることを確認した。

## 10. 本番の AdMob ID（2026-11-13）

### 10.1 設定

| 構成 | `GAD_APPLICATION_IDENTIFIER` | `PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID` |
|---|---|---|
| Release（提出用） | `ca-app-pub-8159885307752022~5623418140` | `ca-app-pub-8159885307752022/2721263497` |
| Debug（開発・ユニットテスト） | Google のサンプル `ca-app-pub-3940256099942544~1458002511` | サンプル `ca-app-pub-3940256099942544/2934735716` |
| QA 版（`scripts/build_qa_app.sh`） | サンプル（コマンドラインで上書きする） | サンプル |

- QA 版は `scripts/build_qa_app.sh <commit> <作業フォルダ> [端末ID]` で作る。指定したコミットを `git archive` で展開し、そのコピーにだけ QA 用の変更を加える。
  - Bundle ID を `com.kokiyamada.PicTrail.v11qa` にする
  - 広告 ID をサンプルにする
  - 進捗画面を最低10秒表示する
  - コミット自体と提出用ビルドには、QA 用の変更は入らない。
- テストデバイス:
  - `PICTRAIL_AD_TEST_DEVICE_IDENTIFIERS` を新しく作った（カンマ区切り、既定は空）。Info.plist の `PicTrailAdTestDeviceIdentifiers` を経由して `requestConfiguration.testDeviceIdentifiers` に渡す。
  - 提出用ビルドでは空。実機で本番 ID を確かめるときだけ、確認用のビルドでその端末のハッシュ ID を入れる。
  - シミュレーターは、SDK が自動でテストデバイスとして扱う（ログ「Ad inspector enabled … on test devices」で確認した）。

### 10.2 検証

| 項目 | 結果 |
|---|---|
| 提出用 Release の Info.plist | 本番のアプリ ID と広告ユニット ID。テストデバイスは空。`NSUserTrackingUsageDescription` は無い |
| 提出用ビルドにサンプル ID（`3940256099942544`）が入っていないか | Info.plist に0件、バイナリに0件 |
| 提出用のソースに QA 用の10秒表示が入っていないか | `qaScanStartedAt` と `qaRemaining` は0件。ViewModel に `Task.sleep` は無い |
| 広告の読み込みに失敗しても全件スキャンが完了するか（広告ユニットをわざと無効にして、シミュレーターで29,205枚） | **PASS**。4.6秒で完了し、広告枠は一度も表示されなかった |
| 本番 ID での広告表示（シミュレーター = テストデバイス） | 表示されなかった。SDK のエラーは **`Code=1 "Account not approved yet"`**。AdMob アカウントが承認されるまで、本番 ID では配信されない。コードの問題ではない。承認されるまでは、広告枠は表示されず、スキャンだけが動く |
| QA 用スクリプト | ビルドが通った。Bundle ID は v11qa、広告 ID はサンプル |
| ユニットテスト | 41件中41件成功。`AdsConfigurationTests` に、アプリ ID と広告ユニット ID が同じアカウントのものであること、既定でテストデバイスが空であることのテストを追加した |

### 10.3 配信地域を決めなくてもできたこと / 残っていること

できたこと: 本番 ID の設定、QA との分離、テストデバイスの仕組み、広告が失敗したときの動作確認、`app-ads.txt` の中身の用意（下）。

`app-ads.txt` に書く1行:

```
google.com, pub-8159885307752022, DIRECT, f08c47fec0942fa0
```

残っていること:

| # | 作業 | 担当 | 備考 |
|---|---|---|---|
| R1 | AdMob アカウントの承認 | Google / ユーザー | AdMob の管理画面で、承認の状況、支払い情報、本人確認を確かめる。承認されるまで本番広告は配信されない |
| R2 | `app-ads.txt` の設置 | ユーザーの判断 → 作業 | App Store に載せるデベロッパ Web サイトのドメインの**ルート**に置く。今のサイトは `kyamada1928.github.io/pictrail-legal/` なので、ルート（`https://kyamada1928.github.io/app-ads.txt`）にはユーザーサイトのリポジトリ `kyamada1928.github.io` が必要（**まだ無い**）。独自ドメインにする方法もある |
| R3 | AdMob のアプリと App Store の掲載を紐付ける | ユーザー | 1.1 の公開後、AdMob → アプリ → ストアにリンク。`app-ads.txt` の確認はその後に行われる |
| R4 | 同意対応 | 地域の判断の後 | EEA・英国・スイスに配信するなら、UMP を実装する（起動時ではなく、広告を出す前に同意を確認し、設定にプライバシーの選択肢への入口を置く）。あわせて AdMob で GDPR メッセージを作る。配信しないなら、App Store Connect でその国を外す |
| R5 | 米国の州の規制 | ユーザーの判断 | AdMob の「米国の州の規制」の設定と、メッセージを出すか |
| R6 | App Privacy | ユーザー | §3.3 の申告案で、App Store Connect を更新する。デバイス ID の「トラッキング」の扱いを決める（ATT を使わないので「なし」を推奨） |
| R7 | プライバシーポリシー | 判断の後 | `policy-1.1` の `[PENDING DECISION]`（配信地域と同意、本番の AdMob 設定）を確定し、1.1 のリリースに合わせて公開する |
| R8 | 広告の内容の制限 | ユーザーの判断 | AdMob → ブロックの管理 → コンテンツの評価の上限（例: PG）、センシティブなカテゴリ |
| R9 | 実機で本番 ID を確かめる | 承認の後 | 端末のテスト ID（SDK が出すハッシュ）を、確認用のビルドの `PICTRAIL_AD_TEST_DEVICE_IDENTIFIERS` に入れて確かめる。提出用ビルドには入れない |

## 11. App Privacy の入力表（2026-11-13、提出用 `622ec1e` 以降に対応）

根拠:
- 同梱 SDK の Privacy Manifest（Google Mobile Ads 13.11.0、UMP 3.1.0）
- 現行の広告設定: 非パーソナライズ、ATT なし、リクエストに付加情報なし、SDK は全件スキャン画面で初めて起動
- アプリ自身の Privacy Manifest: 収集データなし、トラッキングなし

アプリ自身（PicTavi のコード）が端末の外へ送るデータは無い。写真、撮影位置、現在地、写真のメタデータは、端末の中だけで扱う。以下は、広告 SDK が集めるデータの申告。

App Store Connect → App のプライバシー → 「データの収集あり」を選び、次のとおり入力する。

| カテゴリ | データの種類 | 用途（チェックする項目） | ユーザーへのリンク | トラッキング目的 | 根拠 |
|---|---|---|---|---|---|
| 位置情報 | おおよその位置情報 | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | はい | いいえ | GMA: CoarseLocation（linked=true、IP から推定） |
| ID | デバイス ID | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | はい | **いいえ（確定。§13）** | GMA: DeviceID（linked=true、tracking=true は IDFA を使えるとき）。PicTavi は ATT を要求しないので、IDFA は使われない |
| 使用状況データ | 製品の操作 | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | はい | いいえ | GMA: ProductInteraction |
| 使用状況データ | 広告データ | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | はい | いいえ | GMA: AdvertisingData |
| 診断 | クラッシュデータ | 分析 | いいえ | いいえ | GMA: CrashData |
| 診断 | パフォーマンスデータ | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | いいえ | いいえ | GMA: PerformanceData |
| 診断 | その他の診断データ | サードパーティ広告、デベロッパの広告またはマーケティング、分析 | いいえ | いいえ | GMA: OtherDiagnosticData |
| 位置情報 | おおよその位置情報 | （上の行に）**アプリの機能**を追加 | （上の行のまま: はい） | いいえ | UMP: CoarseLocation（AppFunctionality、linked=false）。同意の確認に使う |
| 診断 | パフォーマンスデータ | （上の行に）**アプリの機能**を追加 | （上の行のまま: いいえ） | いいえ | UMP: PerformanceData（AppFunctionality） |
| 使用状況データ | 製品の操作 | （上の行に）**アプリの機能**を追加 | （上の行のまま: はい） | いいえ | UMP: ProductInteraction（AppFunctionality） |

申告しないもの: 写真やビデオ、正確な位置情報、連絡先、ユーザーのコンテンツ、検索履歴、購入、財務情報、ヘルスケア、身元情報。アプリから送っていない。

「トラッキング目的で使用されるデータ」: **なし（確定）**。判断の根拠は §13（ATT の有無だけでなく、非パーソナライズ、IDFA なし、トラッキング用ドメインなし、メディエーションなし、データブローカーなし）。

確認方法: Xcode の Organizer で、提出用の Archive を右クリック → 「Generate Privacy Report」で、SDK の申告をまとめた PDF を出せる。上の表と照らし合わせる。

UMP の行について: 2026-11-13 に同意フロー（UMP）を実装した（§12）ので、UMP の申告も必要になった。App Store Connect では、データの種類ごとに用途をまとめて選ぶので、GMA の行に「アプリの機能」を加えた結果が入力内容になる。

### 11.1 配信地域と同意方式（2026-11-13 に決定。§12 を参照）

| 箇所 | 日本など（EEA・英国・スイスを除いて配信） | EEA・英国・スイスにも配信（UMP を実装） |
|---|---|---|
| アプリ | 変更なし | UMP の同意フロー（広告を要求する前に同意を確認する）と、設定タブのプライバシーの選択肢を実装する（私の作業）。AdMob で GDPR メッセージを作る |
| App Privacy | 上の表のまま | 上の表に加えて、UMP の申告（おおよその位置情報、パフォーマンスデータ、製品の操作、目的は「アプリの機能」、リンクなし）を足す |
| プライバシーポリシー（`policy-1.1`） | EEA の同意の段落と、PENDING の枠を削除する | EEA の同意の段落を残し、PENDING の枠だけを削除する |
| App Store Connect の配信国 | EEA・英国・スイスを外す | すべての国 |
| 米国の州の規制（AdMob） | 設定するかどうかを決め、ポリシーの PENDING（コンテンツの評価と州の設定）を確定する | 同じ |

## 12. 確定した広告の設定（2026-11-13、`6aee26b`）

| 項目 | 決定 | 実装・確認 |
|---|---|---|
| App Store の配信地域 | **配信条件を満たせるすべての国・地域で同時公開**（2026-11-13 に「日本のみ」から変更。App Store Connect での設定はユーザー） | アプリには地域で分岐する処理も、地域を限定する文言も無い（`3a0d803` のソースと Archive の文字列で確認）。アプリの変更は不要 |
| 広告の内容の上限 | G（一般向け） | `requestConfiguration.maxAdContentRating = .general`。テスト `testAdsAreLimitedToGeneralAudiences` |
| パーソナライズ / ATT | 非パーソナライズ、ATT なし（変更なし） | `publisherPrivacyPersonalizationState = .disabled`、`NSUserTrackingUsageDescription` なし |
| 同意 | 世界中で配信するので、UMP で同意を確認する（EEA・英国・スイスは同意、米国の対象州はオプトアウト） | 全件スキャン画面で最初に広告を要求する前に、UMP が端末のある地域を判定し、同意が必要な地域（EEA、英国、スイス、規制のある米国の州）でだけフォームを表示する。`canRequestAds` のときだけ広告を要求する。スキャンは同意も広告も待たない |
| 同意の変更 | 設定タブ「広告のプライバシー設定 / Ad Privacy Settings」 | 前回の確認で必要とされた人にだけ表示する（端末内に保存した結果で判定し、通信しない）。タップすると UMP を更新してフォームを出す。フォームの読み込み中（`FormError.unavailable`）は、0.5秒おきに最大10回再試行する |
| デバッグ | Debug ビルドだけ `-PicTaviConsentGeography EEA/USState/Other` | Release では無効 |

### 12.1 シミュレーターでの確認（Debug = Google のサンプル ID、UMP のデバッグ地域）

| # | 項目 | 結果 |
|---|---|---|
| C1 | EEA: スキャン画面で同意フォーム（Consent / Do not consent / Manage options）が出る。同意前は広告が出ず、同意後に広告が出る | PASS |
| C2 | EEA: 再起動後の設定タブに「Ad Privacy Settings」が出て、タップすると同意を変更するフォームが表示される | PASS（最初は UMP エラー Code 7「フォームの読み込み中」で表示されなかった。再試行を入れて修正した） |
| C3 | 規制のない地域: フォームは出ず広告が出る。設定タブに項目は出ない | PASS |
| C4 | EEA: 同意フォームに答えないまま実際に全件スキャン（29,205枚）をすると、4.1秒でスキャン画面が閉じ、全件が表示される | PASS |
| C5 | 端末の実際の地域（日本）: フォームは出ない | C3 と同じ判定（シミュレーターは日本の IP） |
| C6 | EEA: 「Do not consent」を選んだ後も、スキャン画面に広告（限定的な広告）が出る | 出た（Google は同意が無い場合に限定広告を配信する。`IABTCF_gdprApplies=1`） |
| U1 | 米国の対象州: 最初のスキャンで同意フォームは**出ず**、広告が出る（オプトアウト方式） | PASS。`IABGPP_GppSID=7`（米国の全国プライバシー）、GPP 文字列が保存される。設定タブの入口が必要と記録される |
| U2 | 米国の対象州: 設定タブ「Ad Privacy Settings」→「My data preferences」（Allow the sale or sharing of my data / Don't sell or share my data / Save and close）が表示される | PASS（フォームには新しいアイコンが表示される） |
| U3 | 米国の対象州: 「Don't sell or share my data」→「Save and close」でオプトアウトが記録される | PASS。GPP の usnat セクションを解読: SaleOptOut / SharingOptOut / TargetedAdvertisingOptOut = 1（オプトアウト済み）。選択前は 2（オプトアウトなし） |
| U4 | 米国の対象州: オプトアウト後もスキャン画面に広告が出て、スキャンは完了する | PASS（もともと非パーソナライズ。GMA は GPP を読んで処理を制限する） |

確認できなかった範囲:
- テストに使ったメッセージは、Google のサンプルアプリ ID に紐付いたテスト用のもの。本番（`ca-app-pub-8159885307752022~5623418140`）では、ユーザーが AdMob で公開したメッセージが表示されるので、公開後に文言とボタン構成を確認する必要がある。
- オプトアウトによって、Google 側で広告配信がどう変わるか（サーバー側の処理）は、アプリからは観察できない。端末に GPP 文字列が保存され、SDK がそれを読む前提で動いていることまで確認した。
- 米国内での実機確認はしていない（シミュレーターのデバッグ地域のみ）。

### 12.2 ユーザーが AdMob で行う設定（リリース前に必須）

AdMob の管理画面のメニュー名は変わることがあるので、見つからない場合は「プライバシーとメッセージ」の中を探す。

**A. 欧州の規制（GDPR。EEA・英国・スイス）のメッセージ**
1. AdMob → 「プライバシーとメッセージ」→「欧州の規制」（European regulations）→「メッセージを作成」。
2. アプリ: **PicTavi**（アプリ ID `ca-app-pub-8159885307752022~5623418140`）を選ぶ。
3. 言語: **英語**と**日本語**を追加する（EEA の利用者の多くには英語が出る。必要ならほかの EU の言語も足す）。
4. 同意の選択肢: 「同意する（Consent）」「管理（Manage options）」に加えて、**「同意しない（Do not consent）」を表示する**ようにする（拒否を同意と同じ手軽さで選べるようにするため）。
5. 広告パートナー: 既定（Google が推奨する広告パートナーの一覧）のままにする。メディエーションは使っていない。
6. プライバシーポリシーの URL: `https://kyamada1928.github.io/pictrail-legal/privacy.html`
7. スタイル（色、ロゴ）を確認し、「公開」する。

**B. 米国の州の規制のメッセージ**
1. 「プライバシーとメッセージ」→「米国の州の規制」（US state regulations）で、**規制のある州でのデータ処理の制限を有効**にする（設定がある場合）。
2. 「メッセージを作成」→ アプリ: PicTavi → 言語: 英語（必要なら日本語も）。
3. オプトアウトのメッセージ（「Do not sell or share my personal information」の画面）の文言とプライバシーポリシーの URL（上と同じ）を確認し、「公開」する。
4. このメッセージは最初には表示されず、アプリの設定タブ「Ad Privacy Settings」から開く（U1〜U3 と同じ動作）。

**D. 本番の文言を確認する方法（公開した後）**
1. AdMob のメッセージ編集画面のプレビューで、英語と日本語の表示を確認する。
2. シミュレーターで本番のメッセージを表示する（実機も実際の地域も不要）。Debug ビルドに本番のアプリ ID を上書きし、起動引数 `-PicTaviConsentGeography EEA`（または `USState`）で起動する。
   - シミュレーターは UMP で常にデバッグ対象になり、GMA でも自動でテストデバイスになるので、本番の広告ユニットでもテスト広告しか出ない。
   - EEA: 全件スキャンを実行すると、本番の同意メッセージが出る。
   - USState: 一度スキャンした後、設定 → Ad Privacy Settings で本番のオプトアウトのメッセージが出る。
   - ビルドのコマンド（私が実行する）: `xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Debug -destination 'id=<シミュレーター>' GAD_APPLICATION_IDENTIFIER="ca-app-pub-8159885307752022~5623418140" PICTRAIL_FULL_SCAN_BANNER_AD_UNIT_ID="ca-app-pub-8159885307752022/2721263497" build`
3. 実機（任意）: EEA や米国にいるときか、VPN を使ったときに、TestFlight 版で全件スキャン画面と設定を開く。

**C. そのほか**
1. 「ブロックの管理」→「コンテンツの評価の上限」→ **G** にする（アプリ側でも G に制限しているが、アカウント側でもそろえる）。
2. アカウントの承認を待つ（現在は `Account not approved yet`）。
3. 公開した後、TestFlight のビルドを EEA または米国から使えない場合は、メッセージの表示は確認できない。シミュレーターのデバッグ地域で確認した動作（C1〜C6、U1〜U4）を根拠にする。

## 13. App Privacy の「トラッキング」の判断（2026-11-13 に確定）

「ATT を出さないから」だけでは判断せず、最終的な SDK の設定とデータの使われ方から判断した。

| 観点 | 最終の設定・事実 | トラッキングへの影響 |
|---|---|---|
| 広告のパーソナライズ | `publisherPrivacyPersonalizationState = .disabled`（すべての地域・すべての利用者で非パーソナライズ） | PicTavi のデータを、他社のデータと結び付けたターゲティング広告には使わない |
| 広告 ID（IDFA） | ATT を要求しない → iOS は IDFA を返さない（ゼロ） | 他社のアプリやサイトをまたいで端末を結び付ける ID が無い |
| デバイス ID | SDK が使えるのは、アプリやベンダーの単位の ID（IDFV など）だけ | 同じ開発者の範囲を超えて結び付けることはできない |
| GMA の Privacy Manifest | `NSPrivacyTracking` は未宣言、`NSPrivacyTrackingDomains` は空。`DeviceID` だけ `tracking=true`（IDFA を使える場合を想定した申告） | IDFA が無い構成では当てはまらない。トラッキング用のドメインへの通信も宣言されていない |
| UMP | すべてのデータが tracking=false（目的は「アプリの機能」） | 影響なし |
| メディエーション、ほかの広告ネットワーク、解析 SDK | 使っていない | 影響なし |
| データブローカーへの提供 | していない | 影響なし |
| 利用者の選択 | EEA は TCF で同意を管理し、米国の対象州は GPP でオプトアウトを記録する（C1〜C6、U1〜U4） | 法律が求める選択肢は用意している |

**結論: 「トラッキング目的で使用されるデータ」は「なし」で申告する。** §11 の表のトラッキング列は、すべて「いいえ」で確定する（デバイス ID も「いいえ」）。

根拠: Apple の定義では、トラッキングは「アプリで集めた利用者や端末のデータを、他社のデータと結び付けてターゲティング広告や広告の測定に使うこと、またはデータブローカーと共有すること」。この構成では、他社のデータと結び付けるための ID（IDFA）が無く、パーソナライズも無効にしている。

アップロードした Archive（`PicTavi-1.1-1-3a0d803`）のバイナリでも確認した（2026-11-14）:
- 同梱の Privacy Manifest は3つ。アプリ本体は `NSPrivacyTracking=false`、トラッキング用ドメインは空。GMA と UMP にも、トラッキング用ドメインの宣言は無い。`tracking=true` は GMA の `DeviceID` の1件だけ。
- GMA は SPM でアプリ本体に静的リンクされている（`Frameworks/GoogleMobileAds.framework` は 51KB のスタブ）。そのため、アプリ本体のバイナリに、GMA の `ASIdentifierManager`（IDFA）と `ATTrackingManager` の参照がある。PicTavi のソースには、どちらも無い。
- `NSUserTrackingUsageDescription` が無いので、ATT の許可は得られない。そのため `advertisingIdentifier` は常にゼロになる。これまでのすべての検証（シミュレーター、実機の QA 版）で、ATT のダイアログは一度も出ていない。

残っているリスクと対応:
- Xcode の Privacy Report（Organizer → Archive → Generate Privacy Report）は、SDK の申告どおり「Device ID: Tracking」と表示する。審査で聞かれた場合は、次のように説明する（App Store Connect の審査メモに入れてもよい）:
  > PicTavi does not request App Tracking Transparency, so the IDFA is unavailable. All ad requests are non-personalized (Google Mobile Ads `publisherPrivacyPersonalizationState = disabled`). The Device ID tracking flag in the Google Mobile Ads privacy manifest applies only when the IDFA is authorized, which never happens in PicTavi.
- 次のどれかを行う場合は、判断をやり直す（「はい」になり、ATT が必要になる可能性が高い）: パーソナライズ広告を有効にする、ATT を導入する、メディエーションやほかの広告ネットワークを追加する、解析 SDK を追加する。
