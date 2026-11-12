# PicTrail Go-Live WBS

Last updated: 2026-11-10

このドキュメントは、PicTrail v1.0 の公開までの経緯と、配信一時停止後の再公開（v1.0.1）トラック、v1.1候補をAI/人間が素早く把握するための圧縮版WBSです。

## Current Status

- App name: `PicTrail`
- Bundle Identifier: `com.kokiyamada.PicTrail`
- SKU: `PICTRAIL-IOS-001`
- Xcode project / target / scheme / folder: `MapAlbum` のまま維持
- `1.0 (1)`: App Store Review で Guideline 5.1.1(iv) リジェクト
- `1.0 (2)`: Apple審査通過済み、App Store公開済み
- その後、ユーザー（開発者）操作により配信一時停止中
- 配信停止の理由・日付の詳細: 未確認（リポジトリに記録なし）
- `1.0 (2)` のソース: `release/1.0.1` ブランチのコミット `a59fcf0`、タグ `v1.0-build2` で固定（2026-11-10）。配布バイナリとの完全一致はmtime推定のみで未証明
- 再公開前監査（2026-11-10）: CRITICAL 0 / HIGH 4（F01〜F04）/ MEDIUM 8 / LOW 2。現行 `1.0 (2)` のままの配信再開は No-Go
- 現在フェーズ: `1.0.1 (3)` 修正実装済み・自動テスト成功・Archive作成済み。**実機QA待ち**
- 2026-11-11: TestFlight `1.0.1 (3)` を実機（iOS 27.2.1）で起動すると「写真を読み込んでいます」から進まず、Watchdogで終了した（REPUB-037）。**Build 3 は再公開に使用しない**。2026-11-12: 根本原因（地図カメラと注釈の更新ループ。v1.0 (2) から存在した潜在的な欠陥）を実機で特定し、修正した。2026-11-12: 修正を正式に採用し、`1.0.1 (4)` の Archive を作成した（**再公開候補**。アップロードは人間）
- 2026-11-12: TestFlight `1.0.1 (4)` で、写真へのアクセスを Limited にした状態で「選択写真を変更」を押すと SIGABRT（`-[PHPhotoLibrary presentLimitedLibraryPickerFromViewController:completionHandler:]: unrecognized selector`）が起きた（REPUB-039）。原因は PhotosUI.framework がリンクされていなかったこと（v1.0 (2) から）。修正して `1.0.1 (5)` を作成した。**Build 4 も再公開候補から外す**
- 再公開Go/No-Go: WAITING（`1.0.1 (4)` の実機QA・ポリシー更新・再審査の結果待ち。Build 4 は再公開候補にすぎない）
- App Store Connect操作: このリポジトリ作業では実施しない（人間が実施）

## Immutable Constraints

- Xcode project / target / scheme / folder 名は `MapAlbum` のまま維持する
- Bundle Identifier は `com.kokiyamada.PicTrail` のまま維持する
- Team / Signing はこのWBS更新では変更しない
- App Store Connect上の設定変更はこのリポジトリでは行わない
- 写真本体、位置情報、端末内メタデータを外部送信しない方針を維持する
- 全件スキャンで保存するのは地図表示に必要なメタデータのみ
- 広告SDK / IAP / 全件スキャン収益化は後続フェーズ。入れる場合は `PROD-001` または `MON-014` で再判断する
- 現行版では広告SDK / IAP / StoreKit未導入。広告SDK導入は現在フェーズの実装対象外

## Verified QA

- 起動する
- アプリ名が `PicTrail` になっている
- 写真アクセスで詰まらない
- 全写真許可で地図に写真が出る
- Limited Photo Access で破綻しない
- 地図移動で下部トレイが切り替わる
- 下部トレイのタップで撮影地点へ移動する
- 下部トレイ長押しで詳細表示される
- 写真詳細が見られる
- 写真一覧の右端スクラブバーが動く
- 全件スキャン開始/進捗/キャンセルが動く
- 全件スキャン後、再起動時にローカルインデックス結果が再利用される
- 再起動後に地図/一覧が破綻しない
- 現在地ボタンでクラッシュしない
- TestFlightでインストールできる
- 写真/位置情報を外部送信しない方針が維持されている
- 重大クラッシュなし

## WBS

### DONE

| タスクID | タスク名 | 完了状態 |
|---|---|---|
| GL-001 | Go-live スコープ確定 | TestFlight初回配布スコープ整理済み |
| GL-002 | アプリ名称変更 | ユーザー向け名称は `PicTrail` |
| GL-003 | Bundle Identifier 確認 | `com.kokiyamada.PicTrail` |
| GL-004 | Version / Build Number 方針 | `1.0 (1)` |
| GL-005 | Release ビルド確認 | 成功済み |
| GL-006 | Archive 作成 | 成功済み |
| GL-007 | App Store Connect アップロード | Build `1.0 (1)` upload / processing 完了 |
| GL-008 | TestFlight 内部配布設定 | group作成、内部テスター追加、招待済み |
| GL-009 | テスター向け説明文作成 | What to Test入力済み |
| GL-010 | 写真アクセス QA | 基本挙動確認済み |
| GL-011 | 高速モード QA | 地図に写真が表示されることを確認済み |
| GL-012 | 全件スキャン QA | 開始/進捗/キャンセル確認済み |
| GL-013 | ローカルインデックス QA | 再起動後の再利用と地図/一覧安定を確認済み |
| GL-014 | 地図操作 QA | 地図移動で下部トレイ切替確認済み |
| GL-015 | 下部トレイ QA | タップ/長押し挙動確認済み |
| GL-016 | 写真詳細 QA | 詳細表示確認済み |
| GL-017 | 写真一覧 QA | 右端スクラブバー確認済み |
| GL-018 | 現在地ボタン QA | 重大クラッシュなし |
| GL-019 | ローンチ画面 QA | 起動とアプリ名確認済み |
| GL-025 | プライバシー文言確認 | Onboardingの現在地説明を実装と矛盾しない文言へ修正済み |
| GL-026 | Info.plist 権限文言確認 | 写真アクセス/位置情報の権限文言を実装内容に合わせて修正済み |
| GL-027 / ASC-005 | App Privacy 回答準備 | App Privacyを「データの収集なし」方針で回答/公開済み |
| GL-028 / ASC-006 | Privacy Policy URL準備 | Privacy Policy URL登録済み: `https://kyamada1928.github.io/pictrail-legal/privacy.html` |
| GL-032 | 内部TestFlight Go/No-Goレビュー | GO |
| GL-033 | TestFlight 配布実行 | 招待と実機インストール完了 |
| GL-035 | アプリアイコン作成 | PicTrail AppIcon反映済み |
| ASC-001 | App Store Connect アプリ作成 | 作成済み |
| ASC-002 | Bundle ID / Capability 確認 | Build表示済み |
| ASC-003 | TestFlight 情報入力 | What to Test入力済み |
| ASC-004 | Export Compliance 確認 | 対応済み |
| ASC-007 | 内部テスター設定 | 設定済み |
| PROD-002 | App Store掲載情報準備 | 説明、キーワード、カテゴリ、Support URL等を入力済み |
| PROD-003 | スクリーンショット準備 | App Store用スクリーンショット登録済み |
| PROD-004 | 年齢レーティング回答 | App Store Connectで回答済み |
| PROD-005 | 審査提出 | App Store Reviewへ提出済み |
| REV-001 | 写真権限前ボタン文言修正 | Guideline 5.1.1(iv) 指摘に対応し、権限リクエスト前ボタンを `写真へのアクセスを許可する` から `続ける` へ修正済み |
| PROD-006 | 審査結果対応 | `1.0 (2)` がApple審査通過 |
| PROD-001 | App Store本番公開 | `1.0 (2)` をApp Store公開（公開日の記録は未確認） |
| REPUB-001 | 公開済みソースの基準点固定 | `v1.0-build2` タグ、`build/` を `.gitignore` に追加 |
| REPUB-002 | 再公開前監査 | `~/workplaces/_reports/PicTrail/20261110-003844-republication-audit.md`（F01〜F14） |

### PARTIAL

| タスクID | タスク名 | 残り作業 |
|---|---|---|
| GL-024 | Limited Access 文言確認 | 1.0.1で選択変更の反映を修正（REPUB-012）。文言レビューと実機確認が必要 |
| GL-029 | 広告スタブ方針確認 | 1.0.1でReleaseから広告プレースホルダーを非表示（REPUB-017）。収益化の再判断は `DEC-20260712-001` のまま |
| GL-034 | 初回フィードバック回収 | 内部TestFlight基本QAは完了。追加フィードバック/クラッシュ監視は継続 |

### 再公開トラック（v1.0.1）

| タスクID | ステータス | タスク名 | 内容 / 次の作業 | 優先度 |
|---|---|---|---|---|
| REPUB-010 | DONE (自動テスト) | F01 全件スキャンのキャンセル | 取消伝播、世代IDで古い結果・進捗を破棄、書込トークンでキャンセル後の保存を拒否 | High |
| REPUB-011 | DONE (自動テスト) | F02 GPS変更への追従 | インデックス読込時に現在のPHAssetの位置・日時を優先、位置削除写真を除外し保存も更新 | High |
| REPUB-012 | DONE (自動テスト) | F03 写真アクセス変更への追従 | バックグラウンドからの復帰時の再確認（Limited時もスキャン中は中断しない）、Limited picker完了後の再読込、拒否時のメモリ・インデックス消去、Limited縮小時の範囲外記録削除 | High |
| REPUB-013 | DONE (実機未確認) | F04 プライバシーポリシー導線 | 設定タブにリンク追加。URLはHTTP 200を確認。アプリ内で開く動作は実機確認待ち | High |
| REPUB-014 | DONE (自動テスト) | F05 バックアップ除外 | 保存毎・既存ファイル読込時に `isExcludedFromBackup`、ファイル保護クラス明示 | Medium |
| REPUB-015 | DONE (実機未確認) | F06 不要な測位の防止 | 現在地ボタン待ちのときだけ `requestLocation()` | Medium |
| REPUB-016 | DONE | F07 Privacy Manifest | `PrivacyInfo.xcprivacy`（UserDefaults / CA92.1）をArchiveに同梱確認 | Medium |
| REPUB-017 | DONE | F08 広告プレースホルダー | Releaseでは非表示（`#if DEBUG`） | Medium |
| REPUB-018 | DONE (自動テスト) | F09 読込モード競合 | 世代IDで古いロード結果を破棄 | Medium |
| REPUB-019 | DONE | テスト基盤 | `MapAlbumTests` 23件 | Medium |
| REPUB-020 | DONE | バージョン更新・Archive | `1.0.1 (3)`、`build/PicTrail-1.0.1-3.xcarchive` | High |
| REPUB-037 | DONE (修正・実機計測済み、`release/1.0.1` にコミット、Build 4 に反映) | 起動時ローディング停止・Watchdogクラッシュ（iOS 27.2.1） | **根本原因**: `Map` のカメラが `.automatic` のまま残ると、Mapは注釈が更新されるたびに注釈全体が収まるよう表示範囲を合わせ直す。一方、注釈は表示範囲（`onMapCameraChange` → `updateVisibleMapRect`）から再計算される。この2つが相互に更新を起こし、2状態の間を往復し続けていた。`.automatic` のままになるのは、`updateInitialCameraIfNeeded` の判定条件が `visibleRegion == nil` だったため（最初のカメラ変更イベントが読み込み完了より先に届くと、初期カメラが設定されない）。v1.0 (2) にも同じ欠陥があり、同じ実機で同じく停止したため、Build 3 によるデグレではない。**修正**: 初期カメラの設定を専用のフラグ（`hasPositionedInitialCamera`）で判定する。**実機計測**（40〜50秒）: B3 と v1.0 は約9,200〜9,950回往復、CPU 140〜167%、メモリが1.5〜1.6GBまで増加。修正版は MapScreen の再計算4回、CPU は起動後ほぼ0%、メモリ160〜245MBで安定、ハングなし、バックグラウンドとの往復でも終了しない。回帰テスト2件、全27件成功 | Critical |
| REPUB-038 | DONE (Archive) / TODO (人間: アップロード) | 1.0.1 (4) Archive | 地図カメラの修正、日付精度の修正、F01〜F09 を含むコミットから作成。Build 3 は使わない | Critical |
| REPUB-039 | DONE (修正・テスト) / TODO (人間: 実機確認) | Limited ピッカーのクラッシュ（TestFlight Build 4） | クラッシュログ2件（2026-11-12 23:56 / 23:57、SIGABRT）。`openLimitedPhotoPicker()` → unrecognized selector。`otool -L` で確認したところ、v1.0 (2)、Build 3、Build 4 のすべてで PhotosUI がリンクされていなかった（カテゴリメソッドしか使っていないため、リンカーが外していた）。**修正**: アプリターゲットに PhotosUI.framework を明示的にリンク。回帰テスト `PhotoLibraryLinkageTests`（修正前に失敗することを確認）。全28件成功 | Critical |
| REPUB-040 | DONE (Archive) / TODO (人間: アップロード) | 1.0.1 (5) Archive | REPUB-037 / 039、日付精度の修正、F01〜F09 を含むコミットから作成。Build 3 と Build 4 は使わない | Critical |
| REPUB-030 | TODO (人間) | 実機QA | `NEXT_TASK_PROPOSAL.md` Candidate 1 の手順 | High |
| REPUB-031 | TODO (人間) | プライバシーポリシー更新 | 保存項目・保持・削除（権限撤回時の削除）・バックアップ除外・Apple地図サービスとの区別を追記 | High |
| REPUB-032 | TODO (人間) | App Privacy再確認 | 「データの収集なし」のままでよいか、1.0.1 バイナリと照合 | Medium |
| REPUB-033 | TODO (人間) | 変更のレビュー・コミット・main反映 | `release/1.0.1` の差分レビュー。approve/mergeは人間 | High |
| REPUB-034 | TODO (人間) | 1.0.1 アップロード・審査提出 | App Store Connectで実施 | High |
| REPUB-035 | TODO (人間) | 再公開Go/No-Go判断・配信再開 | 審査通過・実機QA合格後に判断 | High |
| REPUB-036 | TODO (人間) | 配信停止理由の記録 | 停止日・理由・判断者を `DECISIONS.md` に記録 | Medium |

### v1.1 候補

| タスクID | 内容 | 由来 |
|---|---|---|
| V11-001 | `PHPhotoLibraryChangeObserver` による写真追加・削除の差分反映 | 監査F03残り・品質確認 |
| V11-002 | 詳細画像の取得失敗・iCloud取得中の表示と再試行 | F10 |
| V11-003 | 大量写真の実機計測とメインスレッド負荷軽減 | F11 / GL-023 |
| V11-004 | 地図・現在地のプライバシー文言の精緻化（開発者サーバーとApple地図の区別） | F13 |
| V11-005 | 保存済みインデックスをユーザーが削除する設定項目 | F05関連 |
| V11-006 | オンボーディング（権限前）からのプライバシーポリシー導線 | F04関連 |
| V11-007 | ビルド・テストCI | FUP-20260624-001 |
| V11-008 | iPadレイアウト / ネイティブ対応の検討 | 品質確認 |
| V11-009 | 英語対応（iOS の言語設定に従う。手動変更の方式は DEC-20261113-001） | `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md` §1 |
| V11-010 | 全件スキャン時の広告（申請・準備は AD-01〜10。DEC-20261113-002） | `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md` §2 |

### 既存 TODO（継続）

| タスクID | ステータス | タスク名 | 次の作業 | 優先度 |
|---|---|---|---|---|
| GL-020 | TODO | iPhone SE レイアウト確認 | REPUB-030 に含める | High |
| GL-021 | TODO | 標準 iPhone レイアウト確認 | REPUB-030 に含める | High |
| GL-022 | TODO | Pro Max レイアウト確認 | 必要に応じて追加実機QA | Medium |
| GL-023 | TODO | 大量写真端末 QA | REPUB-030 で最低1回、詳細はV11-003 | High |
| GL-030 | TODO | クラッシュログ確認方針 | 再公開後にクラッシュ情報を確認 | Medium |
| GL-031 | TODO | 既知の制約整理 | 再公開判断に反映 | Medium |
| ASC-008 | TODO | 外部テスター方針確認 | 1.0.1 実機QAでTestFlight外部配布を使うか判断 | Medium |

## Production Go/No-Go Criteria

Apple審査結果後に最低限確認すること:

- App Store Connectの審査ステータス
- Appleからのメール
- Resolution Center
- 承認時の公開方法が手動/自動のどちらか
- 公開前の最終表示、価格、配信地域、掲載情報
- リジェクト時の対応方針
- 追加QA/フィードバックで本番公開を止める重大問題がないこと

No-Go条件:

- 起動直後クラッシュ
- 写真アクセス後に地図/一覧へ進めない
- 写真本体、位置情報、端末内メタデータを意図せず外部送信する可能性がある
- 写真権限、現在地権限、全件スキャン説明が混同される
- 全件スキャンがキャンセル不能、またはUI操作不能になる
- プライバシー説明に未確認の重大項目が残る

## Privacy / Monetization Notes

- 写真本体は保存しない
- 写真本体はサーバーへ送信しない
- 位置情報は端末内で地図表示にのみ利用する
- 全件スキャンで保存するのは地図表示用メタデータのみ
- 現在地は地図移動目的のみで利用する
- Limited Photo Access時は「選択されている写真のみ表示」と説明する
- 広告SDK導入前は広告由来のデータ収集は発生しない前提
- 広告SDK導入時は ATT / App Privacy / Privacy Policy / Apple審査要件を再確認する
- 写真本体、写真の撮影位置情報、現在地、写真メタデータを広告SDKへ渡さない
- 無料広告導入時も「広告視聴を機能解除の強制条件にする」設計は審査リスクとして別途確認する
- 有料買い切りを導入する場合は「スキャン高速化」ではなく「広告非表示」として扱う

## Next Human Actions

0. **REPUB-040**: Organizer から `1.0.1 (5)` をアップロードし、実機QA（REPUB-030）を行う。特に Limited アクセスでの「選択写真を変更」（設定タブ）と「選択を変更」（地図画面）を確認する。Build 3 と Build 4 は配布・審査提出に使わない。診断アプリ3つは QA の後に削除する
1. `release/1.0.1` ブランチの差分（コード・テスト・ドキュメント）をレビューし、コミット・main反映を判断する
2. `1.0.1 (3)` を実機にインストールし、`NEXT_TASK_PROPOSAL.md` Candidate 1 の実機QAを実施する
3. 公開中のプライバシーポリシーを更新する（REPUB-031）
4. App Privacy（データの収集なし）を 1.0.1 で再確認する
5. App Store Connectで 1.0.1 (3) をアップロード・審査提出する
6. 審査通過・実機QA合格後に再公開Go/No-Goを判断し、配信を再開する
7. 配信停止の理由・日付を `DECISIONS.md` に記録する
