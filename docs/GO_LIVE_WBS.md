# MemoryMap TestFlight Go-Live WBS

Last updated: 2026-06-28

このドキュメントは、MemoryMap の TestFlight go-live までに必要な作業を整理するための WBS です。
対象は TestFlight 配布までであり、App Store 本番公開の最終審査対応は一部準備タスクのみ含みます。

## 目的

- TestFlight 配布に必要な作業を漏れなく見える化する
- Go/No-Go 判断基準を明確にする
- 初回リリースで許容する制約を事前に合意する
- App Store Connect / TestFlight / プライバシー準備を前倒しする

## スコープ

### スコープ内

- TestFlight 配布可能な iOS ビルドの作成
- 実機 QA
- 写真アクセス、位置情報、端末内処理に関する確認
- App Store Connect のアプリ登録準備
- TestFlight 内部テスター配布準備
- TestFlight / ホーム画面 / Xcode 上のアプリ名称を MemoryMap に統一する準備
- プライバシー説明、権限文言、広告表示予定の整理
- Go/No-Go 判定

### スコープ外

- App Store 本番公開
- 課金
- ログイン
- サーバー同期
- SNS 共有
- AI 旅行記生成
- Android 対応
- 広告 SDK の本実装
- クラウド保存
- 写真本体の保存

## Go/No-Go 判定基準

Go 条件:

- TestFlight 用ビルドが Debug ではなく配布構成で作成できる
- 実機で起動、写真アクセス許可、地図表示、写真詳細表示が確認できる
- 写真本体や位置情報が外部送信されない設計が維持されている
- 写真アクセス許可文言とアプリ内説明が矛盾していない
- Limited Photo Access 時の挙動が致命的に破綻しない
- 全件スキャンをキャンセルできる
- 全件スキャン中に UI が固まらない
- クラッシュ再現性のある重大不具合がない
- App Store Connect のプライバシー回答方針が整理済み
- TestFlight テスター向け説明文が準備済み

No-Go 条件:

- 起動直後にクラッシュする
- 写真アクセス許可後に写真一覧または地図表示へ進めない
- 写真本体、位置情報、端末内メタデータを意図せず外部送信する可能性がある
- 現在地権限、写真権限、アプリ内全件スキャンの説明が混同される
- 全件スキャンでキャンセル不能または UI 操作不能になる
- TestFlight ビルド作成またはアップロードが完了できない
- プライバシー説明に未確認の重大項目が残っている

## 初回リリースで許容する制約

- 高速モードは最近の位置情報付き写真 1,000 件を上限とする
- 全件スキャンのローカルインデックス保存は現行方式を維持する
- 写真一覧のスクラブバーは大まかな移動のみ対応し、年月プレビューは未実装でよい
- 地図クラスタリングは現行の地理グリッド方式でよい
- 場所名ラベルや年月フィルタは未実装でよい
- 広告 SDK は未導入でよく、広告枠スタブのみでよい
- 広告 SDK の本実装は App Store 本番公開前に再判断する
- TestFlight 内部テスター配布を優先し、UI 文言の細かな磨き込みは後続改善でよい
- 端末や写真枚数によって全件スキャン時間が長くなる可能性は許容する

## 広告付き全件モードに関する注意点

- UI 文言では `Full Access` を使わない
- iOS の写真アクセス権限と、アプリ内の「全件スキャン」を明確に分けて説明する
- 広告 SDK は初回 TestFlight では未実装でよい
- `ScanAdView` などの広告枠スタブは、将来差し替え可能な構造として扱う
- 広告 SDK の本実装は、App Store 本番公開前に収益性、審査影響、プライバシー影響を踏まえて再判断する
- 広告表示予定がある場合、App Store Connect のプライバシー回答で広告 SDK 導入後のデータ収集有無を再確認する
- 全件スキャン中も写真本体は保存しない
- 保存対象は地図表示に必要なメタデータのみとする
- 広告 SDK 導入前後でプライバシーポリシーと App Privacy Nutrition Labels の更新が必要になる可能性がある

## WBS

| タスクID | タスク名 | 作業内容 | 完了条件 | 優先度 |
|---|---|---|---|---|
| GL-001 | Go-live スコープ確定 | TestFlight 初回配布で含める機能と含めない機能を確認する | スコープ内/外が本ドキュメントで合意済み | High |
| GL-002 | アプリ名称変更 | TestFlight 上、ホーム画面上、アプリ内表示名を MemoryMap に統一する。Xcode project / target / scheme 名は大規模リネームを避けるため現状維持する | `CFBundleDisplayName`、ローンチ表示、オンボーディング、主要なアプリ内表示が MemoryMap になっている。Bundle Identifier、Team、Signing、project / target / scheme 名は変更していない | High |
| GL-003 | Bundle Identifier 確認 | App Store Connect 登録に使う Bundle ID を確認する | Apple Developer / Xcode / App Store Connect で矛盾がない | High |
| GL-004 | Version / Build Number 方針 | 初回 TestFlight 用の version と build number を決める | `CFBundleShortVersionString` と `CFBundleVersion` の方針が決まっている | High |
| GL-005 | Release ビルド確認 | Simulator または実機向け Release ビルドを実行する | Release build が成功する | High |
| GL-006 | Archive 作成 | Xcode で TestFlight 用 Archive を作成する | Organizer に Archive が作成される | High |
| GL-007 | App Store Connect アップロード | Archive を App Store Connect へアップロードする | App Store Connect にビルドが表示される | High |
| GL-008 | TestFlight 内部配布設定 | Internal Testing グループを作成し、テスターを追加する | 内部テスターへ配布可能な状態になる | High |
| GL-009 | テスター向け説明文作成 | TestFlight の What to Test を作成する | テスターが確認すべき操作が明記されている | High |
| GL-010 | 写真アクセス QA | notDetermined / authorized / limited / denied / restricted を確認する | 各状態で致命的な詰まりがない | High |
| GL-011 | 高速モード QA | 位置情報付き写真 1,000 件上限で地図表示を確認する | 地図、Annotation、下部トレイが表示される | High |
| GL-012 | 全件スキャン QA | 全件スキャン開始、進捗表示、キャンセルを確認する | UI が固まらずキャンセル可能 | High |
| GL-013 | ローカルインデックス QA | 全件スキャン結果の次回起動時利用を確認する | 次回起動でキャッシュ利用できる | Medium |
| GL-014 | 地図操作 QA | 地図移動、ズーム、クラスタ表示、クラスタタップを確認する | 表示崩れや致命的な遅延がない | High |
| GL-015 | 下部トレイ QA | 表示範囲内写真の更新、タップ移動、長押し詳細を確認する | タップ/長押しの挙動が期待通り | High |
| GL-016 | 写真詳細 QA | 写真本体、撮影日時、緯度経度、小地図を確認する | 表示に必要な情報が確認できる | High |
| GL-017 | 写真一覧 QA | 一覧表示、スクラブバー操作、写真選択を確認する | 大量写真でも大まか移動が可能 | Medium |
| GL-018 | 現在地ボタン QA | 現在地権限要求、移動、拒否時 Alert を確認する | 権限状態に応じて破綻しない | Medium |
| GL-019 | ローンチ画面 QA | 起動時の表示とフェードアウトを確認する | 起動導線を阻害しない | Medium |
| GL-020 | iPhone SE レイアウト確認 | 小型端末で主要画面を確認する | 主要 UI が重ならない | High |
| GL-021 | 標準 iPhone レイアウト確認 | 標準サイズで主要画面を確認する | 主要 UI が自然に見える | High |
| GL-022 | Pro Max レイアウト確認 | 大型端末で主要画面を確認する | 不自然な余白や崩れがない | Medium |
| GL-023 | 大量写真端末 QA | 可能であれば写真枚数が多い実機で確認する | 初回表示と一覧操作が許容範囲 | High |
| GL-024 | Limited Access 文言確認 | 限定写真アクセス時の説明を確認する | OS 権限とアプリ内モードが混同されない | High |
| GL-025 | プライバシー文言確認 | 写真、位置情報、端末内処理の説明を確認する | 誤解を招く表現がない | High |
| GL-026 | Info.plist 権限文言確認 | `NSPhotoLibraryUsageDescription` と位置情報説明を確認する | 実際の用途と一致している | High |
| GL-027 | App Privacy 回答準備 | App Store Connect のプライバシー回答項目を整理する | 回答方針が記録されている | High |
| GL-028 | プライバシーポリシー準備 | 必要に応じて公開 URL と内容を準備する | TestFlight / App Store Connect で必要な情報が揃う | High |
| GL-029 | 広告スタブ方針確認 | 全件スキャン画面の広告枠がスタブであることを整理する | 広告 SDK 未導入であることが明記されている | Medium |
| GL-030 | クラッシュログ確認方針 | TestFlight で収集するクラッシュ情報の確認手順を決める | テスターからの不具合報告導線がある | Medium |
| GL-031 | 既知の制約整理 | 初回配布で許容する制約を TestFlight 説明に反映する | テスターが制約を理解できる | Medium |
| GL-032 | Go/No-Go レビュー | QA 結果と未解決課題を確認して配布判断する | Go または No-Go が明確に記録される | High |
| GL-033 | TestFlight 配布実行 | 内部テスターへビルドを配布する | テスターがインストール可能 | High |
| GL-034 | 初回フィードバック回収 | テスターからクラッシュ、UX、写真読み込みのフィードバックを集める | 次回修正候補が整理される | Medium |
| GL-035 | アプリアイコン作成 | MemoryMap 用のアプリアイコンを作成し、Assets.xcassets へ組み込む | 実機ホーム画面、Archive、App Store Connect でアイコンが表示される | High |

## App Store Connect / TestFlight 準備タスク

名称方針:

- App Store Connect / TestFlight 上のアプリ名は `MemoryMap` とする
- 実機ホーム画面に表示されるアプリ名は `MemoryMap` とする
- アプリ内でユーザーに見える名称は `MemoryMap` とする
- Xcode project / target / scheme / フォルダ名は、大規模リネームによる破損リスクを避けるため当面 `MapAlbum` のまま維持する
- Bundle Identifier は `com.kokiyamada.MemoryMap` とする
- Team / Signing 設定は変更しない

GL-002 実施メモ:

- `CFBundleDisplayName` を `MemoryMap` に設定済み
- ローンチ表示、オンボーディング、設定内説明のユーザー向け名称を `MemoryMap` に変更済み
- Xcode project / target / scheme / フォルダ名は安全のため `MapAlbum` のまま維持
- Bundle Identifier は後続の GL-003 対応で `com.kokiyamada.MemoryMap` に変更済み

GL-035 実施メモ:

- MemoryMap 用の AppIcon 1024px ベース画像を作成済み
- `MapAlbum/Assets.xcassets/AppIcon.appiconset` に iPhone 用 AppIcon サイズと iOS marketing 用 1024px 画像を組み込み済み
- Xcode target の `ASSETCATALOG_COMPILER_APPICON_NAME` を `AppIcon` に設定済み
- Debug / Release simulator build で Asset Catalog のコンパイルと `AppIcon60x60@2x.png` / `Assets.car` の生成を確認済み
- 実機ホーム画面、Archive、App Store Connect 上の目視確認は TestFlight go-live QA で実施する

GL-003 / GL-004 / GL-005 / GL-006 事前確認メモ:

- Bundle Identifier は `com.kokiyamada.MemoryMap`
- 現在の Marketing Version は `1.0`
- 現在の Build Number は `1`
- 初回 TestFlight は `1.0 (1)` で開始し、再アップロードごとに Build Number のみ `2`, `3` と増やす方針を推奨
- Release simulator build は成功済み
- `xcodebuild archive` による iOS Archive 作成は成功済み
- Archive 内の表示名は `MemoryMap`
- Archive 内の Bundle Identifier は `com.kokiyamada.MemoryMap`
- Archive 内の AppIcon は `AppIcon60x60@2x.png` / `Assets.car` として含まれている
- Archive は現在 `Apple Development` 署名で作成されているため、TestFlight アップロード時は Organizer / exportOptions で App Store Connect 向けの配布署名にする必要がある
- Team、Signing、Xcode project / target / scheme 名は変更していない

GL-003 Bundle Identifier 変更メモ:

- 変更前: `com.kokiyamada.MapAlbum`
- 変更後: `com.kokiyamada.MemoryMap`
- `Info.plist` の `CFBundleIdentifier` は `$(PRODUCT_BUNDLE_IDENTIFIER)` 参照のため、Xcode build settings の変更で反映される
- App Store Connect には旧 Bundle Identifier `com.kokiyamada.MapAlbum` では登録しない
- Apple Developer / App Store Connect 側では `com.kokiyamada.MemoryMap` の App ID / アプリレコードを作成する
- Debug simulator build / Release simulator build は `com.kokiyamada.MemoryMap` で成功済み
- iOS Archive は `com.kokiyamada.MemoryMap` で作成成功済み
- Archive 内の `CFBundleDisplayName` は `MemoryMap`
- Archive 内の `CFBundleIdentifier` は `com.kokiyamada.MemoryMap`
- Archive 内に `AppIcon60x60@2x.png` / `Assets.car` が含まれることを確認済み
- Archive は `Apple Development` 署名のため、TestFlight アップロード前に App Store Connect 配布署名で export / validation を行う

| タスクID | タスク名 | 作業内容 | 完了条件 | 優先度 |
|---|---|---|---|---|
| ASC-001 | App Store Connect アプリ作成 | App 名、Primary Language、Bundle ID、SKU を登録する | App Store Connect にアプリが作成される | High |
| ASC-002 | Bundle ID / Capability 確認 | 写真、位置情報、その他 Capability の必要性を確認する | 不要な Capability が有効になっていない | High |
| ASC-003 | TestFlight 情報入力 | Beta App Description、What to Test、Feedback Email を入力する | TestFlight 配布情報が揃う | High |
| ASC-004 | Export Compliance 確認 | 暗号化利用に関する回答を確認する | App Store Connect で回答済み | High |
| ASC-005 | App Privacy 準備 | データ収集、トラッキング、端末内処理の扱いを整理する | App Privacy 回答方針がまとまる | High |
| ASC-006 | Privacy Policy URL 準備 | 必要に応じてプライバシーポリシー URL を準備する | URL が利用可能 | High |
| ASC-007 | 内部テスター設定 | Apple ID / グループ / 配布対象を設定する | テスターが招待済み | High |
| ASC-008 | 外部テスター方針確認 | 外部テスター配布を行うか確認する | 初回は内部のみか外部も含むか決定済み | Medium |

## プライバシー準備チェック

- 写真本体は保存しない
- 写真本体はサーバーへ送信しない
- 位置情報は端末内で地図表示にのみ利用する
- 全件スキャンで保存するのは地図表示用メタデータのみ
- 現在地は地図移動目的のみで利用する
- OS の写真アクセス権限とアプリ内の読み込みモードを混同させない
- Limited Photo Access 時は「選択されている写真のみ表示」と説明する
- 広告 SDK 導入前は広告由来のデータ収集は発生しない前提
- 広告 SDK 本実装は App Store 本番公開前の再判断事項とする
- 広告 SDK 導入時は App Privacy 回答を再確認する

## TestFlight What To Test 案

```text
MemoryMap は、写真ライブラリ内の撮影場所付き写真を地図上で見返すアプリです。

確認してほしいこと:
- 写真アクセス許可後、地図上に写真が表示されるか
- 地図を動かすと下部トレイの写真が切り替わるか
- 下部トレイの写真をタップすると撮影地点へ移動するか
- 下部トレイの写真を長押しすると詳細が大きく表示されるか
- 写真一覧で右端のバーを使って大まかに移動できるか
- 全件スキャンを開始、進捗確認、キャンセルできるか

注意:
- 写真や位置情報は端末内で処理されます。
- 写真本体は保存・アップロードされません。
- 初回版では一部 UI やスキャン性能に制約があります。
```

## リスクと対策

| リスク | 影響 | 対策 |
|---|---|---|
| 大量写真ユーザーで初回表示が遅い | 体験悪化 | 高速モードを初期値にし、全件スキャンは任意実行にする |
| 全件スキャンが長い | 離脱 | 進捗表示、キャンセル、広告枠スタブを維持する |
| Limited Photo Access で写真が少なく見える | 誤解 | 選択中の写真のみ表示している説明を出す |
| 権限説明が混同される | レビュー/ユーザー理解に影響 | OS 権限とアプリ内モードを別表現にする |
| 広告 SDK 導入後のプライバシー変更 | 審査/表示義務に影響 | 初回 TestFlight では広告枠スタブのみとし、本番公開前に SDK 導入を再判断する |
| スクラブバーが見つけにくい | 写真一覧 UX 低下 | 実機 QA 後にヒント表示や年月プレビューを検討する |

## Go-Live 前チェックリスト

- [ ] Release build が成功している
- [ ] アプリ名が MemoryMap に統一されている
- [ ] アプリアイコンが実機ホーム画面、Archive、App Store Connect で確認できる
- [ ] Archive 作成が成功している
- [ ] App Store Connect へビルドアップロード済み
- [ ] TestFlight 内部テスターが設定済み
- [ ] What to Test が入力済み
- [ ] 写真アクセス許可フローを確認済み
- [ ] Limited Access フローを確認済み
- [ ] 高速モードを確認済み
- [ ] 全件スキャン開始/進捗/キャンセルを確認済み
- [ ] 地図Annotation/クラスタ/下部トレイを確認済み
- [ ] 写真詳細表示を確認済み
- [ ] 写真一覧スクラブバーを確認済み
- [ ] プライバシー説明を確認済み
- [ ] Go/No-Go 判定を記録済み
