# MapAlbum 実装内容サマリ

## 概要

MapAlbumは「地図で開く、あなたの写真フォルダ。」をコンセプトにしたiOSネイティブアプリ。

写真ライブラリ内の位置情報付き写真をPhotoKitで取得し、MapKitの地図上に写真サムネイルとして表示する。
ユーザーが地図を移動・ズームすると、現在表示中の地図範囲に含まれる写真だけが下部トレイに表示される。

現在はMVP本体に加えて、UI改善を効率化するためのMock Preview環境、Debug限定UI確認メニュー、写真一覧タブ、現在地へ移動する補助機能、表示件数やサムネイルキャッシュの軽量なパフォーマンス対策も入っている。

## 技術スタック

- Swift
- SwiftUI
- PhotoKit
- MapKit
- CoreLocation
- iOS 17以上
- サーバーなし
- ログインなし
- DB保存なし
- 写真と位置情報は端末内で処理

## 現在の主なファイル構成

```text
MapAlbum/
  MapAlbumApp.swift
  Info.plist

  Models/
    PhotoAssetItem.swift

  Services/
    PhotoLibraryService.swift
    PhotoImageManager.swift
    LocationService.swift

  ViewModels/
    PhotoMapViewModel.swift

  Views/
    OnboardingView.swift
    MapScreen.swift
    MapPhotoAnnotationView.swift
    PhotoTrayView.swift
    PhotoThumbnailView.swift
    PhotoDetailView.swift
    PhotoListView.swift
    UIDebugMenuView.swift

  Utilities/
    LocationUtils.swift
    DesignConstants.swift
    MockPhotoDataFactory.swift
    PerformanceLogger.swift

docs/
  IMPLEMENTATION_SUMMARY.md
  ui_mock_preview_summary.md
  full_implementation_summary.md
```

## アプリ起動と画面分岐

`MapAlbumApp.swift` で `PhotoMapViewModel` を `@StateObject` として生成し、アプリ全体へ `environmentObject` として注入している。

起動時に `refreshAuthorizationStatus()` を呼び、写真アクセス権限を確認する。

画面分岐:

- 写真アクセスが `authorized` または `limited`: `MainTabView`
- `notDetermined` / `denied` / `restricted`: `OnboardingView`

`MainTabView` は以下の2タブ構成。

- 地図: `MapScreen`
- 写真一覧: `PhotoListView`

## オンボーディング

`OnboardingView.swift`

写真アクセス未許可時、または拒否/制限状態で表示される。

表示内容:

- 写真に保存されている撮影場所を使って地図上に表示する
- 写真や位置情報は端末内で処理する
- サーバーには送信しない
- 写真ライブラリへのアクセス許可が必要

操作:

- 未決定状態では「写真へのアクセスを許可する」ボタンでPhotoKitの権限リクエスト
- 拒否/制限状態では「設定を開く」ボタンで設定アプリへ遷移

## 写真ライブラリ権限と写真取得

`PhotoLibraryService.swift`

PhotoKitを使って写真アクセス状態の確認と権限リクエストを行う。

対応している状態:

- `notDetermined`
- `authorized`
- `limited`
- `denied`
- `restricted`

写真取得仕様:

- `PHAssetMediaType.image` のみ
- `asset.location != nil` の写真のみ
- `creationDate` の新しい順
- 最大1000件程度
- `PHAsset.localIdentifier` をIDとして使用
- `creationDate` と `coordinate` を保持

動画は対象外。

## データモデル

`PhotoAssetItem.swift`

```swift
struct PhotoAssetItem: Identifiable, Hashable {
    let id: String
    let asset: PHAsset?
    let coordinate: CLLocationCoordinate2D
    let creationDate: Date?
    let mockTitle: String?
    let mockHue: Double
}
```

本番写真では `asset` に `PHAsset` が入る。
Mock Preview用の写真では `asset` は `nil` になり、`mockTitle` と `mockHue` を使ってダミーサムネイルを描画する。

`Hashable` / `Equatable` は `id` ベース。

## ViewModel

`PhotoMapViewModel.swift`

主な責務:

- 写真アクセス権限の状態管理
- PhotoKitからの写真読み込み
- 地図表示範囲内の写真抽出
- Map Annotation用写真の上限管理
- 下部トレイ用写真の並び替えと件数制限
- 写真地点へのフォーカス
- 現在地への移動
- Preview用初期データ注入

主な状態:

- `authorizationState`
- `authorizationStatus`
- `photos`
- `visiblePhotos`
- `annotationPhotos`
- `cameraPosition`
- `focusedPhoto`
- `selectedPhoto`
- `isLoading`
- `errorMessage`
- `locationErrorMessage`
- `isRequestingCurrentLocation`

Preview用に以下の初期化口を追加している。

```swift
init(
    service: PhotoLibraryService = PhotoLibraryService(),
    locationService: LocationService? = nil,
    previewPhotos: [PhotoAssetItem],
    visibleRegion: MKCoordinateRegion?,
    errorMessage: String? = nil
)
```

## 地図画面

`MapScreen.swift`

SwiftUI `Map` を使って写真をAnnotation表示する。

主な構成:

- 地図本体
- 写真サムネイルAnnotation
- 取得済み写真数 / 表示範囲内写真数のステータスバー
- 下部写真トレイ
- 現在地へ移動するボタン
- ローディング表示
- 現在地取得エラーAlert

地図移動時は `onMapCameraChange(frequency: .onEnd)` で `MKMapRect` と `MKCoordinateRegion` をViewModelへ渡す。
ViewModel側で表示範囲内の写真だけを抽出し、下部トレイを更新する。

## 地図Annotation

`MapPhotoAnnotationView.swift`

地図上の写真サムネイルAnnotationを部品化している。

仕様:

- `PhotoThumbnailView` を使って写真サムネイル表示
- フォーカス中の写真は黄色枠と少し大きめの表示
- 通常時は白枠
- タップで写真詳細画面へ遷移

`Equatable` にして、不要な再描画を減らしやすい形にしている。

## 下部写真トレイ

`PhotoTrayView.swift`

地図範囲内の写真だけを横スクロール表示する。

仕様:

- 表示範囲内写真がない場合は空状態を表示
- 写真がある場合は横スクロールでサムネイル表示
- 写真をタップすると詳細画面ではなく、その写真の撮影地点へ地図を移動
- フォーカス中の写真は黄色枠で表示

この機能が「地図を動かす = 写真フォルダを切り替える」体験の中心。

## 写真詳細画面

`PhotoDetailView.swift`

写真を地図Annotationからタップすると詳細画面へ遷移する。

表示内容:

- 写真本体
- 撮影日時
- 緯度
- 経度
- 小さな地図

Mock写真の場合は実画像ではなく、グラデーションのダミー画像を表示する。

## 写真一覧画面

`PhotoListView.swift`

取得済みの位置情報付き写真をグリッド表示する画面。

仕様:

- `TabView` の「写真一覧」タブで表示
- 写真がない場合は空状態を表示
- 写真をタップすると地図タブへ戻り、その写真の撮影地点へフォーカス
- フォーカス中の写真は黄色枠で表示

## サムネイル取得とキャッシュ

`PhotoImageManager.swift`

`PHCachingImageManager` をラップし、サムネイル取得と簡易キャッシュを担当する。

仕様:

- `PHCachingImageManager` で非同期にサムネイル取得
- `NSCache` でサムネイルをキャッシュ
- キャッシュ上限は `DesignConstants.Performance` で管理
- `PHImageRequestID` を保持し、View消滅時にリクエストキャンセル
- Mock写真ではPhotoKitアクセスせず、ダミーサムネイルを表示

現在の `isNetworkAccessAllowed` は `false`。
iCloud上の未ダウンロード写真まで積極的に取りにいく動きは抑えている。

## 現在地機能

`LocationService.swift`

現在地へ地図を移動する補助機能を追加している。

仕様:

- `CLLocationManager` を使用
- 現在地ボタンは `MapScreen` の右下寄りに表示
- 現在地取得成功時、地図を現在地周辺へ移動
- 拒否/制限/取得失敗時はエラーメッセージをAlert表示
- 設定アプリを開く導線あり

Info.plistには以下を追加済み。

```text
NSLocationWhenInUseUsageDescription
現在地周辺の写真を探しやすくするために使用します。現在地は端末内でのみ使用され、サーバーには送信されません。
```

現在地はサーバー送信せず、地図表示の移動にのみ使用する。

## 位置判定ユーティリティ

`LocationUtils.swift`

主な処理:

- `MKCoordinateRegion` 内に座標が含まれるか判定
- `MKMapRect` 内に座標が含まれるか判定
- 地図表示範囲内の写真だけを抽出
- 表示中心から近い順、同距離なら撮影日時が新しい順に並び替え
- 初期表示用に写真群を収めるRegionを作成
- 経度180度またぎを考慮

## パフォーマンス対策

`PerformanceLogger.swift` と `DesignConstants.Performance`

実装済みの対策:

- Annotation表示上限: `DesignConstants.Map.maxAnnotations`
- 下部トレイ表示上限: `DesignConstants.Tray.maxVisiblePhotos`
- 地図カメラ更新の微小変化を無視
- 表示範囲内写真IDが変わらない場合はPublished更新を抑制
- Annotation写真IDが変わらない場合はPublished更新を抑制
- サムネイルキャッシュ
- Debugビルドで処理時間ログを出力

Releaseビルドでは `PerformanceLogger` は実質no-op。

## DesignConstants

`DesignConstants.swift`

UI調整用の定数を集約している。

主なカテゴリ:

- `Map`: Annotationサイズ、角丸、表示上限、フォーカス時スケール
- `LocationButton`: 現在地ボタンのサイズ、余白、影
- `Tray`: 下部トレイのサムネイルサイズ、高さ、余白、表示上限
- `Performance`: 更新閾値、サムネイルキャッシュ上限
- `Detail`: 詳細画面の余白、地図高さ、角丸
- `Surface`: ステータスバー周辺の余白や角丸

UI改善時は基本的にこのファイルを優先して調整する。

## Mock Preview環境

`MockPhotoDataFactory.swift`

実機の写真ライブラリに依存せずUI確認できるようにMock写真を生成する。

用意しているデータ:

- `normal`: 大阪、京都、東京、海外旅行先を含む通常状態
- `few`: 少量写真
- `empty`: 0件
- `many`: 大阪、京都、東京、Paris、Seoul周辺に多数写真
- `annotationStress`: Annotation上限や大量表示確認用
- `detailPhoto`: 詳細画面Preview用

Mock写真は `PHAsset` を持たず、`PhotoThumbnailView` / `PhotoDetailView` がダミー画像として描画する。

## Xcode Preview

以下のPreviewを用意している。

### MapScreen

- 通常状態 - iPhone SE
- 通常状態 - iPhone
- 通常状態 - Pro Max
- 写真0枚
- 写真大量
- 下部トレイあり
- 下部トレイなし

### OnboardingView

- iPhone SE
- iPhone
- Pro Max

### PhotoDetailView

- iPhone SE
- iPhone
- Pro Max

### PhotoListView

- 通常状態
- 写真0枚
- 写真大量

### UIDebugMenuView

- UI Debug Menu

Previewは `#Preview` ではなく `PreviewProvider` 形式。

## Debug限定 UI確認メニュー

`UIDebugMenuView.swift`

Debugビルド限定で、右上の丸いDebugボタンから開ける。

確認できる画面:

- OnboardingView
- MapScreen 通常状態
- MapScreen 写真0枚
- MapScreen 写真大量
- MapScreen Annotation上限確認
- MapScreen 現在地エラー
- PhotoListView 通常状態
- PhotoListView 写真0枚
- PhotoListView 写真大量
- PhotoDetailView

`#if DEBUG` で囲っているため、Releaseビルドでは表示されない。

## Info.plist

追加済みの権限文言:

```text
NSPhotoLibraryUsageDescription
写真に保存されている撮影場所をもとに、写真を地図上に表示するために使用します。写真や位置情報は端末内で処理されます。
```

```text
NSLocationWhenInUseUsageDescription
現在地周辺の写真を探しやすくするために使用します。現在地は端末内でのみ使用され、サーバーには送信されません。
```

## 実機確認手順

1. `MapAlbum.xcodeproj` をXcodeで開く
2. Signing Teamを設定する
3. iOS 17以上の実機を接続する
4. Debug構成でRunする
5. オンボーディングで写真アクセスを許可する
6. 位置情報付き写真が読み込まれることを確認する
7. 地図上に写真サムネイルAnnotationが表示されることを確認する
8. 地図を移動・ズームし、下部トレイが更新されることを確認する
9. Annotationをタップして詳細画面を確認する
10. 写真一覧タブでグリッド表示を確認する
11. 写真一覧の写真をタップし、地図タブで撮影地点へフォーカスすることを確認する
12. 現在地ボタンを押し、位置情報許可後に現在地周辺へ移動することを確認する
13. DebugボタンからUI Debug Menuを開き、Mock状態を確認する

## ビルド確認

過去に以下のビルド確認を実施済み。

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -project MapAlbum.xcodeproj \
  -scheme MapAlbum \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  build
```

Debugビルド成功。

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -project MapAlbum.xcodeproj \
  -scheme MapAlbum \
  -configuration Release \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  build
```

Releaseビルド成功。

## 既知の制約

- 写真取得は最大1000件程度
- Annotation表示は `DesignConstants.Map.maxAnnotations` で制限
- 下部トレイ表示は `DesignConstants.Tray.maxVisiblePhotos` で制限
- クラスタリングは未実装
- 年月フィルタは未実装
- 場所名の自動ラベルは未実装
- 旅行自動検出は未実装
- サーバー同期は未実装
- AI旅行記生成は未実装
- iCloud上の未ダウンロード写真は現在サムネイル取得で積極的にネットワーク取得しない設定
- 現在地機能は地図移動用の補助機能で、写真の検索ロジック自体は端末内で完結

## 今後の改善候補

- 地図Annotationのクラスタリング
- 年月フィルタ
- Limited Photos選択変更への導線
- iCloud写真サムネイル取得方針の再検討
- 表示範囲内写真抽出のさらなる高速化
- 下部トレイをより大きく展開できるUI
- 写真詳細画面のUI改善
- 写真一覧から詳細画面へ直接遷移する導線
- Snapshotテスト導入
- UI Debug Menuに権限拒否状態やローディング状態を追加
