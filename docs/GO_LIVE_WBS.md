# PicTrail Go-Live WBS

Last updated: 2026-07-20

このドキュメントは、PicTrail v1.0 の内部TestFlight go-live完了状態、App Store Reviewリジェクト対応状態、再提出前の残タスクをAI/人間が素早く把握するための圧縮版WBSです。

## Current Status

- App name: `PicTrail`
- Bundle Identifier: `com.kokiyamada.PicTrail`
- SKU: `PICTRAIL-IOS-001`
- Version / Build: `1.0 (2)` ローカル対応済み。App Store Connect再提出は未実施
- Xcode project / target / scheme / folder: `MapAlbum` のまま維持
- App Store Connect app record: 作成済み
- Build upload / TestFlight processing / Export Compliance: 完了
- Internal Testing group / 内部テスター1名 / TestFlight招待: 完了
- What to Test: App Store Connect / TestFlight に入力済み
- iPhone実機インストール / 基本QA / ローカルインデックスQA: 完了
- Privacy Policy URL: `https://kyamada1928.github.io/pictrail-legal/privacy.html`
- Support URL: `https://kyamada1928.github.io/pictrail-legal/support.html`
- App Privacy回答: 完了
- App Privacy表示: データの収集なし
- 年齢レーティング回答 / App Store掲載情報入力 / スクリーンショット登録: 完了
- App Store Review審査提出: `1.0 (1)` で完了後、Guideline 5.1.1(iv) の指摘あり
- App Reviewリジェクト対応: 写真権限リクエスト前ボタンを中立文言 `続ける` へ修正済み
- 内部TestFlight go-live: DONE
- 内部TestFlight Go/No-Go: GO
- App Store本番公開Go/No-Go: WAITING
- 現在フェーズ: App Reviewリジェクト対応済み / Build `1.0 (2)` 再提出準備
- 重大クラッシュ: 現時点で確認なし
- 新規実装タスク: 現時点では不要。今回の対応は権限前カスタム画面の文言修正とBuild number更新のみ
- 審査再提出: 必要。人間がApp Store ConnectでBuild `1.0 (2)` をアップロード/選択し、再提出する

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

### PARTIAL

| タスクID | タスク名 | 残り作業 |
|---|---|---|
| GL-024 | Limited Access 文言確認 | 挙動は破綻なし。OS権限とアプリ内モードを混同させない文言レビューが必要 |
| GL-029 | 広告スタブ方針確認 | 広告SDK未導入と広告スタブ方針は整理済み。実コード確認と本番公開前の再判断が必要 |
| GL-034 | 初回フィードバック回収 | 内部TestFlight基本QAは完了。追加フィードバック/クラッシュ監視は継続 |
| PROD-001 | App Store本番公開Go/No-Goレビュー | `1.0 (1)` はリジェクト。`1.0 (2)` 再提出後のApple審査結果を待って最終公開判断する |

### WAITING / TODO

| タスクID | ステータス | タスク名 | 次の作業 | 優先度 |
|---|---|---|---|---|
| PROD-006 | IN_PROGRESS | 審査結果対応 | Guideline 5.1.1(iv) 指摘のローカル修正は完了。Build `1.0 (2)` のアップロード/再提出後、審査結果を再確認する | High |
| GL-020 | TODO | iPhone SE レイアウト確認 | 必要に応じて追加実機QA | High |
| GL-021 | TODO | 標準 iPhone レイアウト確認 | 必要に応じて追加実機QA | High |
| GL-022 | TODO | Pro Max レイアウト確認 | 必要に応じて追加実機QA | Medium |
| GL-023 | TODO | 大量写真端末 QA | 可能な場合に継続確認 | High |
| GL-030 | TODO | クラッシュログ確認方針 | 審査待ち中もTestFlight/クラッシュ情報を確認 | Medium |
| GL-031 | TODO | 既知の制約整理 | 審査結果/初回公開判断に反映 | Medium |
| ASC-008 | TODO | 外部テスター方針確認 | 初回公開後の必要性を判断 | Medium |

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

1. Build `1.0 (2)` をApp Store Connectへアップロードする
2. App Store ConnectでBuild `1.0 (2)` を選択する
3. Review Notesに、写真権限前ボタン文言を中立的な `続ける` に修正したことを必要に応じて記載する
4. App Store Reviewへ再提出する
5. 再提出後、App Store Connectのステータス/Appleメール/Resolution Centerを確認する
6. TestFlightでの軽い継続利用とクラッシュ/フィードバック確認を続ける
7. 承認時は公開方法を確認し、公開前最終確認を行う
