# PicTrail 公開再開監査

監査日: 2026-11-06〜2026-11-07 JST。調査・評価のみ。修正実装、commit、push、公開、実データによる通信試験は実施していない。

対象: 作業ツリーの PicTrail 1.0 (2)、Bundle ID `com.kokiyamada.PicTrail`、Project / Target / Scheme `MapAlbum`。基点HEADは `44e4162cf01811cc5a1ace2a7286d02945943c6c`。**開始時から多数の未コミット変更・未追跡アイコン・既存Archiveが存在した。HEAD単独でも、過去のApp Store配布バイナリそのものでもない。** 以下の行番号は監査時の作業ツリーを指す。

## A. 総合判定

**NOT_READY — 公開再開前に重大な修正が必要。**

最優先は写真アクセス撤回と位置情報削除の整合性、および全件スキャンのキャンセル・競合防止。実機検証不足だけでなく、現在のコードに修正すべき具体的な欠陥があるため、この判定とした。

- CRITICAL: 確認なし。個人情報の外部漏洩、認証情報露出、写真原本の破損を実証したものではない。
- HIGH: 5件（A01〜A04、A07）。プライバシー上の不整合とキャンセル欠陥。
- MEDIUM: 7件（A05、A06、A08〜A12）。必要理由API申告、取得タイミング、安定性、検証・公開品質。
- LOW: 1件（A13）。Debugログの識別子。
- Debug / Release Simulator build、Xcode Analyzeは今回成功。ただしUnit/UIテストは対象未設定で実行不能。
- 独自サーバー、写真アップロード、広告・解析・クラッシュ収集SDK、ログイン、IAPの実装は見つからない。一方、MapKit、PhotoKitのiCloudダウンロード、OSバックアップを含めて「通信なし」「すべて端末内のみ」とは言えない。

「静的確認」はコードの経路・欠落を確認した意味で、実機で症状を再現した意味ではない。「推定」はその経路とOS仕様からの影響評価。「未検証」は実測や実機結果がない項目。過去のQA記録を今回のPASSに流用しない。

## B. 公開停止理由の調査結果

### 記録の所在と確認範囲

| 指定記録 | 所在・結果 |
|---|---|
| PROJECT_STATE.md | 存在。最終更新2026-07-20、再提出準備段階の記述 |
| DECISIONS.md | 存在。内部TestFlight GO、App Privacy方針、審査リジェクト修正を記録 |
| GO_LIVE_WBS.md | ルートにはない。`docs/GO_LIVE_WBS.md` に存在 |
| IMPLEMENTATION_REPORT.md | 存在。最後の記録は2026-07-20の5.1.1(iv)対応（1500行〜） |
| PRIVACY_REVIEW.md | ルートにはない。未追跡の `docs/PRIVACY_REVIEW.md` に存在 |
| FOLLOW_UP_ISSUES.md / NEXT_TASK_PROPOSAL.md | 存在。再提出が次タスクとされるが、今回の依頼時点の状況と異なる |
| その他 | ROADMAP、写真取得・クラスタリング設計、実装サマリー、UIレポート、AI/OpenClaw運用資料を照合・検索 |
| Git | ローカル全参照で7コミット、2026-06-23〜06-28。HEADは「本番稼働前の調整中」。reflogにも公開停止記録なし |
| GitHub | `kyamada1928/MapAlbum` の全状態Issue/PRを各100件上限で照会、両方 `[]`。通知や書き込みはしていない |
| TODO/FIXME等 | アプリソースに該当コメントなし。WBSには大量写真QA、端末別QA、クラッシュ確認等の未完了項目あり |

### 確認できたこと

1. `DECISIONS.md` の DEC-20260720-001、`IMPLEMENTATION_REPORT.md:1500` に、写真権限前のボタン「写真へのアクセスを許可する」に対する5.1.1(iv)リジェクトの記録がある。
2. 現在は `OnboardingView.swift:46` が「続ける」。この特定の誘導文言は再発していない。説明→ユーザー操作→OS権限要求という経路も確認した。
3. WBSは再提出準備・本番Go/No-Go待ちのままで、一般公開完了、公開停止日時、停止判断者の具体的理由を記録していない。
4. 既存Archiveは1.0 (1)と1.0 (2)。存在は公開・配布・その後の停止の証明にはならない。

### 確認できなかったこと

ユーザーから提示された「審査通過後に一般公開し、自主的に停止した」という経緯は今回の背景として扱うが、**停止の具体的理由は復元できない**。審査リジェクトと自主停止は別事象であり、A01等を停止理由だったと断定しない。

App Store Connectの配信履歴・Resolution Center原文・開発者メール・過去の実機クラッシュログ・配布IPAとソースの対応は未確認。ローカルGitに存在しない履歴、削除済みIssue、別リポジトリはこの照会では確認できない。次の人手確認では、停止日、最後の配布Version/Build、当時の懸念、再現動画またはクラッシュの有無を照合する。

## C. 発見された問題一覧

作業規模は実装と対象回帰テストの概算。S=半日〜1日、M=1〜3日、L=3〜5日。端末準備・審査待ちは含まず、担当者や結果で変動する。

### A01 — HIGH — 権限撤回・Limited選択変更時に保持データを失効させない

- 該当: `MapAlbum/MapAlbumApp.swift:12`、`MapAlbum/ViewModels/PhotoMapViewModel.swift:107,226,351`、`MapAlbum/Services/PhotoIndexStore.swift:44,65`、`MapAlbum/Services/PhotoImageManager.swift:7`。
- 根拠: 権限更新は起動時のtaskと要求完了時のみ。scene復帰・PhotoKit変更監視がない。Limited picker終了後の再取得もない。拒否への状態変更は配列、選択中写真、サムネイル、ディスクJSONを消去しない。Storeに削除APIがない。
- 発生条件: 全件スキャン後に全許可→Limited/拒否、Limited内で写真を除外、写真削除、設定から許可を戻して復帰するケース。
- 影響: 除外した写真の既存座標・日時・識別子がJSONに残る。プロセスが継続するLimited変更では古い画面・画像・詳細が残り得る。逆に新たな許可・選択写真が反映されない可能性もある。
- 確度: 消去・監視の欠落とディスク残存経路は静的確認済み。OSがプロセスを終了するか、画像をどの時点まで表示できるかは実機未検証。**再起動時はPHAsset再取得でアクセス不能IDを画面から除外する処理がある**が、元のJSONは削除しない。
- 推奨: foreground復帰とPhotoKit変更通知で現在権限を確認し、非同期処理を失効させたうえで配列・選択・画面・独自キャッシュ・保存インデックスを整理する。許可範囲の確定まで古いデータを出さない。拒否時は削除、Limited縮小時は再照合・削除を行う。
- 副作用: キャッシュ再構築、短い再読込、選択中詳細の終了。失効と保存を直列化しないとA02により削除後に復活する。
- 規模: L。公開前: **必須**。
- 公式根拠: Limited選択変更は変更監視で追跡する。[PhotoKitのプライバシー対応](https://developer.apple.com/documentation/photokit/delivering-an-enhanced-privacy-experience-in-your-photos-app)、[Limited picker](https://developer.apple.com/documentation/photos/phphotolibrary/presentlimitedlibrarypicker%28from%3Acompletionhandler%3A%29?changes=_10)。

### A02 — HIGH — 全件スキャンのキャンセルが内部処理に伝わらず、結果が後から反映される

- 該当: `PhotoLibraryService.swift:38-102`、`PhotoMapViewModel.swift:168-223`、`PhotoIndexStore.swift:12-24`（それぞれServices / ViewModels配下）。
- 根拠: `scanLocationPhotoIndex` は `Task.detached` のvalueを待つ。cancelは外側の `fullScanTask` のみ。内部の `Task.isCancelled` は内部タスク自身を見ており、親のcancelを受けない。await後も保存・再読込・UI反映まで取消チェックや世代照合がない。
- 発生条件: スキャン中にキャンセル、直後に再スキャン、またはモード・権限変更。
- 影響: キャンセル画面が閉じてもCPU/メモリ処理と保存が継続し得る。旧スキャンが新しい結果や進捗を上書きし、新タスクのハンドルまでnilにできる。A01の削除後の再保存にもつながる。
- 確度: 同じ親Task→detached→valueという最小Swift再現で **`workerCancelled=false parentCancelled=true reachedPostScanSave=true`**。PhotoKitを使ったアプリ全体の競合再現・保存観測は未検証。写真原本の破損は確認していない。
- 推奨: workerの取消を明示伝播し、列挙中・保存前・UI反映前に確認。ジョブID/世代で古い進捗・完了を拒否。失効と保存の順序を保証し、旧ジョブのcleanupが新ジョブへ触れないようにする。
- 副作用: cancellation handlerと完了処理の設計が必要。MainActor上へ重い列挙を移すだけの修正は避ける。
- 規模: M〜L。公開前: **必須**。

### A03 — HIGH — 写真側で削除・変更したGPSを保存済みレコードから復元する

- 該当: `MapAlbum/Services/PhotoIndexStore.swift:49-60`、`MapAlbum/Models/PhotoAssetItem.swift:38-44`、`MapAlbum/Models/MapAnnotationItem.swift:41-47`、`PhotoMapViewModel.swift:410-444`。
- 根拠: キャッシュ解決時に現PHAssetの存在だけ確認し、位置・日時はJSONの古い値を採用する。現PHAssetのlocationがnilでもレコードを表示する。表示差分も主にID等で、座標・日時の変更を十分に表さない。
- 発生条件: 全件スキャン後に写真アプリで位置を削除・変更、撮影日時変更。その後全件モードで再起動。
- 影響: ユーザーが消した撮影場所を再表示し、誤った位置・日付で案内する。削除写真は起動時の解決で画面から落ちるが、追加写真はキャッシュだけでは増えない。アルバム移動はIDが維持される場合には本アプリの対象外。
- 確度: 古い値が採用されるコード経路を静的確認。端末上での編集反映タイミングは未検証。
- 推奨: PHAsset再解決時に現在のlocation/dateを正とし、locationなし・アクセス不能を除外して保存データも更新。変更監視で更新し、画像・annotation更新用の内容バージョンを持つ。
- 副作用: 復元時の追加メタデータ参照、再描画。毎回の全件再スキャンを必須にする必要はない。
- 規模: M。公開前: **必須**。

### A04 — HIGH — 撮影位置インデックスをバックアップ対象のまま保存する

- 該当: `MapAlbum/Services/PhotoIndexStore.swift:12-24,65-75`。
- 根拠: 保存先はアプリコンテナの `Library/Application Support/MapAlbum/photo-location-index.json`。`isExcludedFromBackup` 指定なし。再生成可能な緯度経度・ID・日時の集合が対象。
- 発生条件: 全件スキャン済みでユーザーがiCloud/コンピュータバックアップを利用する場合。
- 影響: 「端末内のみ」という説明と異なりOSバックアップに入り得る。権限縮小前のデータがバックアップ側に残る可能性もある。
- 確度: 保存先・除外欠落は静的確認、標準バックアップ対象であることはApple資料で確認。実際のユーザーのバックアップ有無・保存内容は未検証。**アプリ独自のアップロードや第三者漏洩を実証したものではない。**
- 推奨: 再生成可能なインデックスをバックアップ除外し、既存ファイルにも適用。atomic置換後も属性を確認する。ファイル保護クラスを明確化し、ロック中の読み書き失敗を処理する。
- 副作用: 復元先で再スキャンが必要。過去のバックアップ中のコピーをアプリが遡及削除できるとは約束しない。
- 規模: S〜M。公開前: **必須**。
- 公式根拠: [File System Basics](https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html)、[Using the file system effectively](https://developer.apple.com/documentation/foundation/using-the-file-system-effectively)。

### A05 — MEDIUM — 現在地ボタン未操作でも現在地取得が走る経路

- 該当: `MapAlbum/Services/LocationService.swift:24-30,78-86`、`MapAlbum/ViewModels/PhotoMapViewModel.swift:56`。
- 根拠: 起動時にLocationServiceを生成。認可状態コールバックでauthorizedなら、要求中continuationの有無に関係なく `requestLocation()` する。Apple仕様では初期認可状態も通知される。
- 発生条件: 過去に現在地を許可した状態で再起動・復帰等の認可通知。
- 影響: ボタン使用時に限るという説明との不一致と不要な測位。結果は要求がなければfinishで捨てられ、独自保存・送信の経路はないためMEDIUM。
- 確度: コードと公式ライフサイクルで確認。位置インジケータ・測位の実機観測は未検証。
- 推奨: ユーザー操作に紐づくpending requestがある場合だけ測位。要求の終了・cancel・必要に応じたtimeoutも一元管理。
- 副作用: 初回許可後に要求が開始しなくなる回帰に注意。
- 規模: S〜M。公開前: **必須（現在の説明を維持するため）**。
- 公式根拠: [Requesting authorization to use location services](https://developer.apple.com/documentation/CoreLocation/requesting-authorization-to-use-location-services?changes=_8_8%2C_8_8&language=objc%2Cobjc)。

### A06 — MEDIUM — UserDefaults利用に対するPrivacyInfo.xcprivacyがない

- 該当: `MapAlbum/Services/PhotoLoadSettingsStore.swift:4-24`、`MapAlbum.xcodeproj/project.pbxproj:238-248`（Resources）。
- 根拠: UserDefaultsで `photoLoadMode` を読み書きするが、ソース、今回のRelease app、既存2 Archiveにマニフェストがない。外部SDKなしでもアプリ自身の必要理由API申告は別問題。
- 発生条件: 新ビルドのApp Store提出・検証。
- 影響: 必要理由API申告不備。これはデータ漏洩そのものではなく、提出適合性の問題。過去の審査結果だけで適合とはしない。
- 確度: 欠落は静的・生成物確認済み。App Store側の今回の検証は未実施。
- 推奨: 自アプリ設定用途に対応する `NSPrivacyAccessedAPICategoryUserDefaults` / `CA92.1` を含むマニフェストを追加してtarget resourcesへ組み込む。他カテゴリの使用有無も最終バイナリで再確認。
- 副作用: 不正な理由・過剰な申告をしない。「データ収集なし」と必要理由API申告を混同しない。
- 規模: S。公開前: **新ビルド提出前に必須**。
- 公式根拠: [Privacy manifest files](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)、[CA92.1の用途](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitypereasons?language=objc)。

### A07 — HIGH — 通信・保持の説明が不十分で、アプリ内ポリシーリンクもない

- 該当: `MapAlbum/Info.plist:25-28`、`MapAlbum/Views/OnboardingView.swift:21-24`、`MapAlbum/Views/PhotoLoadModeSettingsView.swift:7-56`、`MapAlbum/Views/PhotoDetailView.swift:98`、公開Privacy PolicyのOn-Device Processing / Full Scan / Third Parties節。
- 根拠: 現在地をサーバーへ送らないと無限定に説明。実装では撮影位置や現在地をMapのcamera/markerへ渡し、詳細画像はiCloud取得を許可。公開ポリシーには保持期間・消去方法・アクセス撤回後の扱い・OSバックアップ/Appleサービスの区別がない。アプリ内にポリシーURLやLinkがない。
- 発生条件: 通常の地図・詳細利用、保存・権限撤回についてユーザーが確認する場合。
- 影響: 情報の行き先と管理方法を誤認させる。実際の撤回不整合はA01/A03/A04として別に修正する必要がある。
- 確度: 文言・導線欠落・API設定は確認済み。MapKitがannotationの全座標や写真画像そのものをサーバーへ送ると確認したわけではない。地図表示範囲に撮影位置・現在地が反映され、地図取得通信が起こり得る、という評価。
- 推奨: 「開発者のサーバーへアップロードしない」とAppleサービスを区別。保存項目、保持・消去、権限撤回、バックアップを修正後の仕様に合わせる。権限未許可でも届くアプリ内ポリシー導線を用意。App Store Connectの申告を配布予定バイナリと再照合。
- 副作用: 公開ポリシー・アプリ文言・ストア説明の同期が必要。修正前に実現していない削除を約束しない。
- 規模: M。公開前: **必須**。
- 公式根拠: [Review Guideline 5.1.1](https://developer.apple.com/app-store/review/guidelines/#privacy) はポリシーのアプリ内導線と保持・削除・撤回説明を要求。[App Privacy定義](https://developer.apple.com/app-store/app-privacy-details/) に照らすと、OSサービス通信の存在だけで開発者の「データ収集あり」と自動判定することも適切でない。

### A08 — MEDIUM — 全件保持とメインスレッド全走査・ソートの負荷

- 該当: `PhotoLibraryService.swift:16-35,41-49`、`PhotoIndexStore.swift:20-23,33-60`、`PhotoMapViewModel.swift:400-420`、`MapAlbum/Utilities/LocationUtils.swift:65-95`。
- 根拠: 全件配列→JSON Data→デコード配列→ID配列→PHAsset辞書→表示配列を生成する。地図更新の `visiblePhotos` はMainActorから全写真を走査し、候補全体をソートした後で1000件に絞る。reserveCapacityは上限ではない。高速モードも位置付き1000枚に達しなければライブラリ全体を列挙する。
- 発生条件: 数万〜十万枚、広い地図範囲、位置付き写真の少ない大規模ライブラリ、A02の重複ジョブ。
- 影響: UIの停止、メモリ増加、発熱・長い待ち時間のリスク。クラッシュ/Jetsam・実時間は未測定なのでHIGHの実証済み大量写真障害とはしない。
- 確度: O(N)走査・O(K log K)ソートと複数の全件構造は静的確認。端末RAMピーク・処理時間は未検証。
- 推奨: まずRelease実機計測。取消修正後も必要なら領域抽出をバックグラウンド化し世代で採用、上位K選択、PHAsset解決の分割、不要なJSON再読込削減。測定前にSQLite全面移行を決めない。
- 副作用: 表示順変更、古い計算結果の逆流、更新遅延に注意。
- 規模: 計測S〜M、改善M〜L。公開前: **実測必須、改善は結果次第**。

### A09 — MEDIUM — iCloud画像取得失敗が終端状態にならない

- 該当: `MapAlbum/Views/PhotoDetailView.swift:56-70,87-112`、`MapAlbum/Services/PhotoImageManager.swift:30-60`、`MapAlbum/Views/PhotoThumbnailView.swift:45-65`。
- 根拠: 詳細のresult=nilを無視し、info内のエラー・取消を処理しない。ProgressViewのまま。サムネイルはnetwork=falseでiCloudのみの画像がプレースホルダーになるが理由を示さない。リクエスト世代・権限変更に対する遅延callbackの棄却もない。
- 発生条件: 最適化ストレージの未取得写真、オフライン、PhotoKit取得エラー、表示中のアクセス撤回。
- 影響: 終了しないローディング、古い画像反映の可能性。原本消失ではない。
- 確度: nil時の終端欠落は静的確認。実際のiCloudエラー・callback順序は未検証。
- 推奨: loading/loaded/unavailable/failedを区別し再試行導線を用意。progress/error/cancel/degradedを処理し世代で棄却。全サムネイルのnetwork=true化は避ける。
- 副作用: 通信量を増やさないこと、opportunisticの複数callbackを誤って終端扱いしないこと。
- 規模: M。公開前: **失敗表示とiCloud実機確認を推奨必須項目とする**。
- 公式根拠: [PHImageRequestOptions.isNetworkAccessAllowed](https://developer.apple.com/documentation/photos/phimagerequestoptions/isnetworkaccessallowed)。

### A10 — MEDIUM — 読込モード変更と既存ロードの完了順が整合しない

- 該当: `MapAlbum/ViewModels/PhotoMapViewModel.swift:125-163,168-197,372-391`。
- 根拠: `loadPhotos` はisLoadingで後続要求を捨てるが、先行要求の結果が現在モードのものかを確認しない。`startFullScan` はisLoadingと排他されない。
- 発生条件: キャッシュ読込中に設定タブで高速へ変更、または起動時の高速読込中に全件スキャン。
- 影響: モード表示と写真集合・キャッシュ表示がずれ、最後に完了した旧要求に上書きされる。A02を直しても通常ロード間で残る問題。
- 確度: static interleavingで経路確認、実機でのタイミング再現は未検証。
- 推奨: 読込・スキャン・権限の世代を共通管理し、結果採用時に照合。必要な最新ロードを捨てず、取消または後続実行する。
- 副作用: 通知連打による再読込ループを避ける。
- 規模: M（A02と共通部分あり）。公開前: **必須**。

### A11 — MEDIUM — 回帰テストがなく権限・取消・保存を自動検証できない

- 該当: `MapAlbum.xcodeproj/xcshareddata/xcschemes/MapAlbum.xcscheme:28-36`、`MapAlbum.xcodeproj/project.pbxproj:178-235`。
- 根拠: Testablesが空、app targetのみ。`xcodebuild test` はexit 66、`Scheme MapAlbum is not currently configured for the test action.`。
- 発生条件: 今回の修正・将来の変更時。
- 影響: プライバシー関連の回帰をビルド成功だけでは防げない。テスト不存在自体を脆弱性とは扱わない。
- 確度: 実行確認済み。lint設定も見つからない。
- 推奨: 今回の重大修正に必要な最小限のテストtargetと、PhotoKit/Store/Locationの差し替え点を追加。権限撤回後の保存復活、取消後の採用、古いGPSを回帰テストにする。
- 副作用: プロジェクト設定とテスト用抽象化が増える。アプリ全体の抽象化は不要。
- 規模: M、各修正テストは各タスクへ含む。公開前: **重大修正の回帰テストは必須**。

### A12 — MEDIUM — 広告の未実装プレースホルダーがReleaseにも表示される

- 該当: `MapAlbum/Views/FullScanProgressView.swift:35`、`MapAlbum/Views/ScanAdView.swift:3-19`。
- 根拠: `ScanAdView()` はDEBUG条件外で「ここに広告が表示されます」と表示。広告SDKは存在しない。
- 発生条件: 全件スキャン画面。
- 影響: 未完成の公開UIと誤解を招く広告表示。広告データ収集の証拠ではない。
- 確度: Release分岐の静的確認。画面の実機表示は未検証。
- 推奨: 収益化判断は別タスクのまま、現行Releaseから未実装枠を外す。
- 副作用: スキャン画面の余白・レイアウト変化のみ。
- 規模: S。公開前: **削除を推奨**。[Review Guideline 2.1](https://developer.apple.com/app-store/review/guidelines/#performance) の完成性確認に含める。再リジェクトを断定しない。

### A13 — LOW — Debugログへ写真ローカル識別子を出力する

- 該当: `MapAlbum/Services/PhotoImageManager.swift:36-38`、`MapAlbum/Utilities/PerformanceLogger.swift:3-24`。
- 根拠: thumbnail requestのasset IDをprintする。ReleaseではDEBUG分岐がなく、PerformanceLoggerもno-op。
- 発生条件: 実写真を使ったDebug実行・そのログ共有。
- 影響: 写真識別子が端末外の開発ログに含まれ得る。GPS・原画像のReleaseログ出力や外部収集は確認していない。
- 確度: 静的確認済み。
- 推奨: IDの生値を削除し件数・寸法等だけを記録。性能検証ログには合成データを使う。
- 副作用: 個別リクエスト追跡が難しくなる。
- 規模: S。公開前: Releaseの障害ではないが、**実データDebug QA前に対応推奨**。

### データ・通信・構成の横断確認

| 対象 | コード上で確認したこと | 限界・評価 |
|---|---|---|
| 写真権限 | `.readWrite` で現在値確認と要求。authorized/limitedを許可、denied/restrictedをOnboardingへ分岐 | PhotoKit読取に使うアクセスレベル。`performChanges`等の写真編集・削除はない。拒否後復帰/撤回の追従はA01 |
| 保存メタデータ | `PhotoIndexRecord.swift:6-11`: assetLocalIdentifier、creationDate、latitude、longitude、mediaType、lastIndexedAt | 顔、画像バイト、住所、EXIF一式は保存しない。日時・GPSは機微情報。mediaType/lastIndexedAtの必要性は整理候補 |
| EXIF | PhotoKitのlocation/creationDateを利用 | ImageIO等によるEXIF全抽出・外部送信なし |
| 写真本体 | requestImageのUIImageを画面へ保持。独自ファイル保存なし | PhotoKit/iCloud/OSのディスクキャッシュは独自管理外。写真が一切ディスクに残らないとは保証しない |
| サムネイル | PHCachingImageManagerとNSCache。count 360、cost 24MiB、network=false | NSCache上限はアプリ全体のRAM上限ではない。View/PhotoKitキャッシュは別。権限撤回時のflushなし |
| 詳細 | `PhotoDetailView.swift:92-105`、画面幅×scaleの画像要求、network=true | 写真識別対象をPhotoKitへ渡しiCloudからダウンロードし得る。独自サーバーへのアップロードではない |
| 地図 | `MapScreen.swift:13-40`、`PhotoDetailView.swift:35-37`。撮影座標、現在地由来camera、annotationをMapKitへ渡す | Appleの地図取得通信があり得る。表示範囲が位置に依存する。注釈画像/全メタデータの送信は確認していない |
| 現在地 | WhenInUse、100m精度要求、一回測位。独自永続保存なし | OSの位置サービス通信とアプリの明示送信は区別。ユーザー操作限定の欠陥はA05 |
| 独自ネットワーク | appにURLSession、Network/socket、WebKit、CloudKit、SDK送信実装を発見せず | 静的検索とReleaseリンク確認の範囲。通信キャプチャは未実施 |
| 外部URL | アプリ内は `UIApplication.openSettingsURLString` のみ | ポリシーはアプリ内から開けない。Maps外部リンクや写真共有導線なし |
| 開発運用通信 | `scripts/notify-openclaw-pr.ts:84-116` がPR番号/タイトル/URL/作者/ブランチ/件数/CI状態をhookへPOST | app targetに含まれない。diff/写真を読む処理なし。今回は実行していない。PR本文等に個人情報を入れない運用が必要 |
| バックアップ | Application Support JSON、UserDefaults | 写真メタデータJSONの除外欠落はA04。OSバックアップは独自クラウド同期とは別 |
| 削除/再インストール | Keychain、App Groups、独自共有ストレージなし | 通常の完全削除と「Appを取り除く」、バックアップ復元は区別。完全削除後の新規インストール、offload、復元の実機確認は未実施。写真ライブラリ原本は本アプリが削除しない |
| JSON破損 | atomic書込。読込/デコードエラーは空配列、VMは高速モードへfallback | 原本損失を招く経路はない。エラーと空を区別せずReleaseでは説明なし。schema version、座標範囲/ID重複検査、破損ファイル整理はない。低容量・中断・ロック時の復旧は未検証 |
| annotation | 地理グリッド方式、入力1000、出力180、tray30。camera更新はonEnd | MKMapView標準クラスタリングではない。annotation無制限ではないが前処理は全件（A08）。cluster枚数は絞込後の数で全ライブラリの総数ではない |
| 依存 | appはApple frameworksのみ、SPM/CocoaPods/Carthage/vendor framework記録なし。Release `otool -L` もAppleのみ | 第三者SDKのCVE照合対象なし。Apple全SDK/OSの既知不具合がないとは保証しない。OS別実機試験が必要 |
| 権限/設定 | Info.plistの利用説明は写真とWhenInUseのみ。ATS例外、Background modes、Always、カメラ/マイク/ATT、File Sharing設定なし | 写真・位置を扱う目的には概ね必要な範囲。iOS 17+、Swift言語モード5、target family=1（iPhone） |
| signing | 自動署名、ソースにentitlements/追加Capabilities指定なし | Simulatorは署名なしで検証。既存Archiveのcodesign検査ではentitlementsを取得・解釈できず、配布用の最終署名/権限は未確認。Team ID自体を秘密鍵とは扱わない |
| Debug/Release | UI debug menuと性能printはDEBUG条件。ReleaseにDEBUG定義なし | MockPhotoDataFactoryはソース対象に含まれるが、通常のRelease入口からデバッグメニューへ到達する経路なし。広告枠はA12 |
| 秘密情報 | 全7コミットの115 unique blobs中107 text blobsと現trackedファイルに、代表的秘密鍵/token/API keyパターンをローカル走査。該当0 | 値は出力していない。独自形式、バイナリ埋込、到達不能Git objects、GitHub Secrets/端末Keychainの全検査ではない |

Apple提供Mapsの一般的な説明では表示範囲等が通信対象に含まれる。ただしMapsアプリ固有の広告・経路・訪問履歴機能をPicTrailの機能と同一視していない。[Apple Maps & Privacy](https://www.apple.com/legal/privacy/data/en/apple-maps/)。実測なしに特定のドメイン一覧や通信payloadを断定しない。

公開ポリシーはHTTP取得して確認した（最終更新表示July 12, 2026）。[PicTrail Privacy Policy](https://kyamada1928.github.io/pictrail-legal/privacy.html)。App Privacyの「データの収集なし」はリポジトリの申告記録であり、現在のApp Store Connect画面を今回直接確認したものではない。

## D. リファクタリング候補一覧

セキュリティ指摘とは別の、動作を維持するための最小分割候補。全面書換えは不要。

| 優先 | 候補・対象 | 期待効果・注意 |
|---|---|---|
| 1 | 479行の `PhotoMapViewModel` から読込/スキャンの状態機械・世代管理を小さく分離 | A01/A02/A10を同じ規則で扱える。まず現行公開APIを維持し、地図UIまで同時に分割しない |
| 1 | `PhotoLibraryService` / `PhotoIndexStore` に最小のprotocol・保存先注入を追加 | 権限変更、遅い応答、保存失敗を再現可能にする。FileManager注入だけでは現在の保存先が固定 |
| 2 | StoreのI/OとPHAsset解決の責務分離 | 保存・削除の直列化、破損/空/権限エラーの区別。JSON継続で可能 |
| 2 | Thumbnail/Detailの画像要求を小さなloaderで共有 | エラー、取消、degraded、世代、権限失効の処理を揃える。サイズ/network方針の違いは残す |
| 2 | 地図の領域抽出・上位K選択を純粋関数として整理 | MainActor負荷計測と結果比較を容易にする。必要ならバックグラウンド計算 |
| 3 | IDと表示内容変更の区別を整理 | `PhotoAssetItem` equality、annotation signature、cluster代表写真更新を一貫させる。IDだけで内容同一とはしない |
| 3 | 不要状態・補助コードを確認 | selectedPhotoの役割、未使用定数/utility、MockのRelease含有を整理。大きなView全面分割やファイル名一括改名は不要 |
| 3 | LocationUtilsの境界テスト | 日付変更線、世界全体、極付近のregion変換を検証。初期領域の単純min/maxは日付変更線で過度に広くなる候補。実害範囲は未検証 |
| 3 | 開発CIの再現性 | Build/testを追加する際にactionsとtsxの固定化を検討。今回のワークフローは通知専用、`npx --yes tsx` にlockfileなし。侵害を確認したものではない |

ViewはMapScreen 263行（preview込み）、PhotoList 228行、Detail 185行。主な状態・業務処理の集中はViewModelであり、「全Viewを巨大」とは評価しない。非同期処理の責務分離を先行させる。

## E. テスト結果

### 実行環境・コマンド

Xcode 26.3 (17C529)、Simulator SDK 26.2。DerivedDataと検証用プログラムは `/tmp` に出力。既存テスト・ソースは変更していない。アプリを実機/Simulatorへ起動して写真権限を変更する操作はしていない。

```sh
xcodebuild -version
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/PicTrail-Audit-Debug \
  CODE_SIGNING_ALLOWED=NO build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/PicTrail-Audit-Release \
  CODE_SIGNING_ALLOWED=NO build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/PicTrail-Audit-Debug \
  CODE_SIGNING_ALLOWED=NO analyze
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath /tmp/PicTrail-Audit-Debug \
  CODE_SIGNING_ALLOWED=NO test
plutil -lint MapAlbum/Info.plist MapAlbum.xcodeproj/project.pbxproj
otool -L /tmp/PicTrail-Audit-Release/Build/Products/Release-iphonesimulator/MapAlbum.app/MapAlbum
gh issue list --repo kyamada1928/MapAlbum --state all --limit 100 \
  --json number,title,state,body,url,createdAt,closedAt
gh pr list --repo kyamada1928/MapAlbum --state all --limit 100 --json number,title,state,url
git log --all --date=short --format='%h %ad %s'
git reflog --format='%h %gs' -15
curl -L --fail --silent --show-error \
  https://kyamada1928.github.io/pictrail-legal/privacy.html -o /tmp/pictrail-audit-policy.html
```

| 検証 | 今回の結果 |
|---|---|
| Debug build | 初回sandbox下でCoreSimulator/asset tool接続制限により失敗。許可された環境で再実行しexit 0 / BUILD SUCCEEDED |
| Release build | 同上。再実行exit 0 / BUILD SUCCEEDED |
| コンパイラ警告 | 成功した両ビルドでSwiftソースwarning/errorなし。各1件、AppIntents依存がないためmetadata extractionをskipするtool warningあり |
| Analyze | exit 0 / ANALYZE SUCCEEDED、追加診断なし。SwiftのTask取消・プライバシー仕様を証明する解析ではない |
| Unit/UI tests | exit 66、test action未設定。**未実行・PASSではない** |
| plist/project構文 | 両方OK |
| lint | 専用設定/コマンドなし、未実施 |
| 依存 | Releaseのarm64/x86_64両方のリンク先を確認。第三者ライブラリなし |
| マニフェスト | 今回のRelease appと既存Archive2件を検査し0件 |
| 秘密情報走査 | Pythonでgit rev-list / ls-tree / cat-fileを利用しローカルパターン照合。代表パターン該当0。秘密値はログ出力せず |
| GitHub記録 | Issues/PRとも空。PR照会はsandboxネットワーク失敗後に再実行して確認 |
| 公開ポリシー | web取得不可後、curlで確認。sandbox DNS失敗後に再実行成功 |
| 実機性能/権限/通信 | **未実施** |
| 配布用署名Archive・アップロード検証 | **未実施**。既存Archiveのメタデータを読んだだけ |

ビルド等のログ: `/tmp/pictrail-audit-debug.log` / `release.log`（初回失敗）、`/tmp/pictrail-audit-debug-retry.log` / `release-retry.log`（成功）、`/tmp/pictrail-audit-analyze.log`、`/tmp/pictrail-audit-test.log`。一時ファイルはOSに消去され得るため、重要な結果は本文にも記録した。

### キャンセル最小再現

`/tmp/pictrail-cancel-audit.swift` に以下を置き、`xcrun swiftc -parse-as-library -module-cache-path /tmp/pictrail-swift-cache /tmp/pictrail-cancel-audit.swift -o /tmp/pictrail-cancel-audit`、続けて `/tmp/pictrail-cancel-audit` を実行した。親をcancelしてからworkerを再開するゲートを使い、sleepの時間依存を排除した。

```swift
import Foundation
actor Gate {
    var started = false
    var release = false
    func markStarted() { started = true }
    func open() { release = true }
}
@main struct Audit {
    static func main() async {
        let gate = Gate()
        let parent = Task {
            let result = await Task.detached {
                await gate.markStarted()
                while !(await gate.release) { await Task.yield() }
                return Task.isCancelled
            }.value
            print("workerCancelled=\(result) parentCancelled=\(Task.isCancelled) reachedPostScanSave=true")
        }
        while !(await gate.started) { await Task.yield() }
        parent.cancel()
        await gate.open()
        await parent.value
    }
}
```

出力: `workerCancelled=false parentCancelled=true reachedPostScanSave=true`。ここで最後のtrueは**保存に相当する後続コードまで到達した**という印で、実写真JSONを書いた意味ではない。この再現はSwiftタスク構造の証拠であり、既存Unit Testの代替・アプリE2E成功ではない。

## F. 公開再開の判断

### 1. 公開再開前に必要な修正

1. A02/A10: ジョブ取消・世代・保存順序を確立する。
2. A01/A03: 権限撤回・写真変更でディスク/メモリ/UIを失効させ、現在の位置情報だけを使う。
3. A04/A05: バックアップ除外とユーザー操作時だけの現在地取得を保証する。
4. A06/A07: マニフェスト、ポリシー導線、保持/消去/Apple通信の説明を整合させる。
5. A09/A11: 画像取得失敗の終端処理と重要経路の回帰テストを追加する。
6. A12は未実装広告枠を外す小変更を推奨。A08は実機計測に基づき必要な改善を決める。

### 2. 公開再開前に必須の実機検証

個人の実写真・GPSやログを外部送信しない。所有者が承認した検証端末と合成/専用ライブラリを使用する。権限・削除・復元操作は人手で明示的に実施し、現在の利用端末へ自動実行しない。

| ID | 再現手順 | 期待結果・記録 |
|---|---|---|
| QA01 | 初回起動→「続ける」→全許可/Limited/拒否を別初期状態で試す。restricted端末も確認 | OS前ボタンは中立。選択範囲だけが対象。拒否/制限でクラッシュせず、制限を設定変更で必ず解除できると誤案内しない |
| QA02 | 全件スキャン後、OS設定でLimitedへ縮小/拒否→復帰→再起動 | 除外ID/座標/画像が地図・一覧・詳細・JSON・独自キャッシュから消える。実ファイルを端末内で確認。古いjobで復活しない |
| QA03 | Limited pickerで追加/削除。詳細表示中にも変更。写真アプリで写真削除・GPS削除/変更・日時変更 | 再起動不要で更新。位置削除写真を表示しない。追加写真の扱いも確定仕様どおり。アルバム移動で不要な消失なし |
| QA04 | 大規模スキャン開始直後/列挙中/保存直前にcancel→即再開、モード変更を連打 | キャンセル済み結果を採用・保存しない。単一有効jobのみ。進捗逆流・旧jobによる新job解除なし |
| QA05 | 1千/1万/5万/10万枚、位置付き比率低/高でRelease計測。広域地図移動・一覧スクラブ | 時間、最大RAM、メインスレッド停止時間、発熱、cancel完了時間を端末別記録。クラッシュ/Jetsamなし。許容応答時間は事前に人間が決める（現時点未確認） |
| QA06 | 既知の正常index、空、壊れたJSON、未知schema、不正座標/重複IDを専用環境で投入。保存中終了、低容量、ロック→復帰 | 原本は不変。破損を安全に検出し再構築/説明できる。途中ファイルを採用せず、有効indexかfallbackへ戻る |
| QA07 | 位置情報許可済みで起動し未操作→現在地ボタン。初回許可/拒否/一度だけ/概算位置でも確認 | 未操作測位なし。要求時のみ取得。失敗・取消後にローディング解除。Denied/Restrictedで無限待ちしない |
| QA08 | iCloud未取得写真をオフライン/オンライン/低速で詳細表示、戻る、権限変更 | サムネイルの制約を説明。詳細は成功/失敗が確定し再試行可能。不要リクエスト終了、旧画像復活なし |
| QA09 | iPhone SE相当/標準/大型、およびiPadでiPhone互換表示。大きい文字/横向きも確認 | 切れ・タップ不能なし。Limited pickerが適切なpresenterから開く。UIScreen.main依存の画像サイズも確認。iPadネイティブ対応済みとは記録しない |
| QA10 | 新規・既存indexのbackup除外/保護属性を確認。専用端末で完全削除→新規導入、offload→復帰、承認済みバックアップ復元 | 新規インストールに独自indexが残らない。offload/復元は別仕様として確認。旧バックアップ消去を保証しない |
| QA11 | 合成データで地図・現在地・iCloud画像を使いApp Privacy Report等を端末内で確認 | 実通信をAppleサービス/開発者独自/その他に分類。外部へpayloadや画像を送るテストはしない。通信先と説明が整合 |
| QA12 | 修正ビルドのArchiveとApp Store Connectを人手照合 | Bundle/Version/Build、署名entitlements、manifest、App Privacy、ポリシーURL、配信停止状態、最終審査結果が一致 |

対象OSは最低対応iOS 17系と配布時点の利用対象OS。Simulator build成功をiPhone/iPad実動作成功へ読み替えない。過去のTestFlight基本QAは台数・ライブラリ規模・シナリオが不足し、上記を満たす証拠にならない。

### 3. 公開後でも対応可能な改善

重大経路と実機ゲートを満たした後、Dの責務整理、クラスタの画面密度調整、日付変更線の表示改善、詳細な年月ナビ、CIの拡充、Debugログ整理を段階的に行う。JSONからDBへの移行は計測結果が要求したときに限定する。

### 4. 現時点では対応不要

- 認証・ログイン・アカウント削除機能の追加（アカウントがない）。
- 広告SDK/IAP/ATTの実装。プレースホルダー除去と収益化導入は別。
- 独自サーバーや同期の追加、写真本体の暗号化保存機構の新設（独自保存しない）。
- 名称に合わせたXcode project/targetの一括改名。
- 秘密鍵漏洩が起きたという前提での鍵ローテーション。今回その証拠はない。
- 過去の「続ける」修正の差し戻し。現行文言を維持して実機確認する。

## G. 次の実装計画

以下は**次タスクの提案**であり今回未実装。各タスクを小さい差分でレビューし、PRのapprove/merge/公開は人間が行う。

| 順 | タスク・対象 | 実装内容 | 完了条件 | 必要なテスト | 主なリスク |
|---|---|---|---|---|---|
| T0 | テスト基盤: project / scheme、追加Tests、Servicesの最小注入点 | 既存ソースを複製せず、保存先・PhotoKit境界・遅延を制御できる最小構成 | targetが走り、cancel/revokeの失敗ケースを再現できる | 空・正常index、遅延応答のテスト実行 | 抽象化を広げすぎること |
| T1 | A02/A10: PhotoLibraryService / PhotoIndexStore / PhotoMapViewModel | 取消伝播、世代管理、single writer、旧進捗の棄却 | cancel/restart/mode変更で旧jobが保存・画面反映しない | 列挙/保存/読込の各await境界でcancelし、完了順を反転 | cancelとcommitの境界を曖昧にしない |
| T2 | A01: App / ViewModel / ImageManager / IndexStore / MapScreen | 復帰・変更監視、権限失効時のUI/キャッシュ/ディスク消去 | access loss後に古い写真情報が残らず、旧jobでも復活しない | 全→Limited→拒否、Limited追加削除、詳細表示中の失効 | 消去直後の再保存、通知連打 |
| T3 | A03: IndexStore / PhotoAssetItem / MapAnnotationItem / ViewModel | 現PHAssetのGPS/日時で再照合、位置なし除去、内容変更の反映 | GPSを消した写真が次回起動でも復活しない | 同じIDのGPS変更/削除・日付変更・画像編集・削除 | IO増加、IDと表示内容を混同 |
| T4 | A04: PhotoIndexStore | バックアップ除外・既存ファイル移行・保護属性/失敗処理 | 新規/atomic置換/既存ファイルの属性が意図どおり | tmp保存先で属性確認、低容量・ロック・破損の失敗試験 | 旧バックアップまで消えると誤認させない |
| T5 | A05: LocationService / ViewModel | ユーザー要求の有無で測位を制御、完了/取消を一元化 | 未操作でrequestLocationを呼ばない | 初期認可callback、許可/拒否/概算/一度だけ、重複callback | 初回許可後の要求漏れ、continuation二重終了 |
| T6 | A06: 新規PrivacyInfo.xcprivacy / project | UserDefaults理由と必要なprivacy宣言、Resources登録 | Release/Archive内に正しいmanifestが存在 | plist検証、Archive検査、提出前validation | 誤った理由コード、未組込 |
| T7 | A09: PhotoDetailView / PhotoThumbnailView / PhotoImageManager | 画像ロード状態、エラー/再試行、古いcallback無効化 | nil/errorでspinnerが終わり撤回後に画像が戻らない | cloud/offline/degraded/失敗/キャンセル順序 | 全サムネイルの不用意な通信許可 |
| T8 | A07/A12: Onboarding / Settings / Info.plist / ScanAdView / 公開ポリシー別repo | 実装に即した説明、ポリシー導線、未実装広告枠除去 | 権限前・許可後にポリシー到達、説明と保存/通信が一致 | 小画面/大文字、リンク、全件画面、文言レビュー | 外部ポリシー更新・公開は別途明示的な実行指示が必要 |
| T9 | A08: LocationUtils / ViewModel / IndexStore | まずRelease計測。必要なら上位K・背景計算・分割解決 | QA05で合意した閾値と安定性を満たす | 規模別性能、既存表示順、取消、地図移動連打 | 順序変更・遅延・古い結果反映 |
| T10 | QA記録・公開判断 | QA01〜12、過去配布build/停止理由/最終設定の照合 | 必須修正がレビュー済み、実機結果が揃い、人間が再公開GOを判断 | Debug/Release/test、実機、署名Archive | 検証対象と実配布buildの取り違え |

次の一手は **T0＋T1を最初の修正タスクとして実施し、その仕組みを使ってT2を進めること**。先にUIだけを消してもキャンセルされない旧処理から情報が戻り得るため、取消・世代・保存の順序を最初に保証する。

未確認の人間判断は、実機性能の許容閾値、全件モードで新規写真をどう追従するか、追加の手動キャッシュ削除導線、最終的な保持/説明文言、実際の公開停止理由。本監査ではWBS/DECISIONS等を書き換えず、ここに記録した。新規機能の採否やストア公開を推測で確定していない。

## 今回の成果物と変更範囲

追加ファイルは本レポートのみ。実装したアプリ挙動はなし。既存プロダクトコード、WBS、設計書、IMPLEMENTATION_REPORT/PROJECT_STATE/NEXT_TASK_PROPOSAL等は変更していない。修正計画・制約・次アクションは本書に集約し、監査結果をもって停止する。
