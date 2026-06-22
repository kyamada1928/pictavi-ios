# MapAlbum MVP 実装まとめ

## 概要

iOSアプリ「MapAlbum」のMVPを実装した。

コンセプトは「地図で開く、あなたの写真フォルダ。」。
端末内の写真ライブラリから位置情報付き写真を取得し、MapKitの地図上に写真サムネイルとして表示する。
地図を移動・ズームすると、画面下部の写真トレイが現在表示中の地図範囲に含まれる写真へ切り替わる。

サーバー、ログイン、DB保存、現在地取得は使っていない。

## 技術スタック

- iOSネイティブアプリ
- Swift
- SwiftUI
- PhotoKit
- MapKit
- iOS 17以上
- サーバーなし
- ログインなし
- DB保存なし
- 現在地権限なし

## 作成した主なファイル

```text
MapAlbum/
  MapAlbumApp.swift
  Info.plist
  Models/
    PhotoAssetItem.swift
  Services/
    PhotoLibraryService.swift
    PhotoImageManager.swift
  ViewModels/
    PhotoMapViewModel.swift
  Views/
    OnboardingView.swift
    MapScreen.swift
    PhotoThumbnailView.swift
    PhotoDetailView.swift
  Utilities/
    LocationUtils.swift

MapAlbum.xcodeproj/
  project.pbxproj
  xcshareddata/xcschemes/MapAlbum.xcscheme
```

## 実装済み機能

### 1. オンボーディング

`OnboardingView.swift` に実装。

表示内容:

- 写真に保存されている撮影場所を使って、写真を地図上に表示する
- 写真や位置情報は端末内で処理される
- サーバーには送信しない
- 現在地は取得しない
- 写真ライブラリへのアクセス許可が必要

写真アクセス許可ボタンを配置。
拒否または制限状態の場合は、設定アプリを開くボタンに切り替わる。

### 2. 写真ライブラリ権限

`PhotoMapViewModel.swift` と `PhotoLibraryService.swift` に実装。

対応状態:

- `notDetermined`
- `authorized`
- `limited`
- `denied`
- `restricted`

`authorized` と `limited` の場合は写真取得処理へ進む。
`denied` と `restricted` の場合はオンボーディング上で設定アプリへの案内を表示する。

### 3. 位置情報付き写真の取得

`PhotoLibraryService.swift` に実装。

仕様:

- `PHAssetMediaType.image` のみ対象
- `asset.location != nil` の写真のみ対象
- 撮影日時の新しい順に取得
- 最大1000件まで取得
- `PHAsset.localIdentifier` をIDとして使用
- `creationDate` と `location.coordinate` を保持

動画は対象外。

### 4. 地図表示

`MapScreen.swift` に実装。

SwiftUIの `Map` を使い、写真を `Annotation` として表示している。
Annotationには `PhotoThumbnailView` を使い、写真サムネイルを角丸表示する。
Annotationはタップ可能で、写真詳細画面へ遷移する。

大量表示による負荷を避けるため、Annotation表示は最大500件に制限している。

### 5. 下部写真トレイ

`MapScreen.swift` と `PhotoMapViewModel.swift` に実装。

地図の表示範囲が変わるたびに `onMapCameraChange(frequency: .onEnd)` で表示中の `MKCoordinateRegion` をViewModelへ渡す。
`LocationUtils.region(_:contains:)` で各写真が表示範囲内か判定し、下部トレイの写真一覧を更新する。

トレイは横スクロールで、写真をタップすると詳細画面へ遷移する。

画面には以下の件数も表示している。

- 位置情報付き写真数
- 現在の地図範囲内の写真数

### 6. 写真詳細画面

`PhotoDetailView.swift` に実装。

表示内容:

- 写真本体
- 撮影日時
- 緯度
- 経度
- 小さな地図

`NavigationStack` と `navigationDestination` を使って遷移する。

### 7. サムネイル取得

`PhotoThumbnailView.swift` と `PhotoImageManager.swift` に実装。

`PHCachingImageManager` を使って非同期にサムネイルを取得する。
`PHImageRequestOptions.isNetworkAccessAllowed = true` にしており、iCloud上の写真も取得対象にしている。

Annotation用と下部トレイ用は同じViewを使い、サイズを変えて表示している。

### 8. Info.plist

`Info.plist` に以下を追加済み。

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>写真に保存されている撮影場所をもとに、写真を地図上に表示するために使用します。写真や位置情報は端末内で処理されます。</string>
```

現在地権限は要求しないため、`NSLocationWhenInUseUsageDescription` は追加していない。

## 主要な設計

### PhotoAssetItem

`Models/PhotoAssetItem.swift`

```swift
struct PhotoAssetItem: Identifiable, Hashable {
    let id: String
    let asset: PHAsset
    let coordinate: CLLocationCoordinate2D
    let creationDate: Date?
}
```

`CLLocationCoordinate2D` は直接Hashableにせず、`id` のみで `Hashable` と `Equatable` を実装している。

### PhotoMapViewModel

`ViewModels/PhotoMapViewModel.swift`

主な状態:

- 写真アクセス権限
- 取得済み写真一覧
- 現在の地図表示範囲内の写真一覧
- ローディング状態
- エラーメッセージ
- Mapのカメラ位置

View側はこのViewModelを `EnvironmentObject` として参照する。

### LocationUtils

`Utilities/LocationUtils.swift`

地図範囲内に写真が含まれるかどうかの判定を担当。
経度180度またぎも考慮している。

## ビルド確認状況

以下は確認済み。

- `Info.plist` の構文チェックOK
- `project.pbxproj` の構文チェックOK
- `MapAlbum.xcscheme` のXML整形式チェックOK

ただし、この環境ではXcodeライセンスが未同意だったため、`xcodebuild` によるビルド確認は完了していない。

実行時に出たメッセージ:

```text
You have not agreed to the Xcode license agreements.
Please run 'sudo xcodebuild -license' from within a Terminal window to review and agree to the Xcode and Apple SDKs license.
```

管理者権限が必要なため、ユーザー側で以下を実行する必要がある。

```sh
sudo xcodebuild -license
```

その後、Xcodeで `MapAlbum.xcodeproj` を開き、Signing Teamを設定して実機へRunする。

## 実機確認手順

1. `MapAlbum.xcodeproj` をXcodeで開く
2. Target `MapAlbum` の Signing Team を設定する
3. iOS 17以上の実機を接続する
4. Runする
5. 初回起動でオンボーディング画面が表示される
6. 「写真へのアクセスを許可する」をタップする
7. 写真アクセスを許可する
8. 位置情報付き写真が読み込まれる
9. 地図上に写真サムネイルが表示される
10. 地図を移動・ズームすると下部トレイの写真が切り替わる
11. 下部トレイまたは地図Annotationの写真をタップする
12. 詳細画面で写真、撮影日時、緯度経度、小地図を確認する

## 既知の制約

- Annotation表示は最大500件に制限している
- 写真取得は最大1000件に制限している
- クラスタリングは未実装
- 年月フィルタは未実装
- 場所名の自動ラベルは未実装
- Limited Photosの選択変更導線は未実装
- 実機ビルドにはApple Developer Team設定が必要
- この環境ではXcodeライセンス未同意のためビルド実行までは確認できていない

## 次に実装すべき候補

- 地図Annotationのクラスタリング
- 年月フィルタ
- Limited Photos選択変更への導線
- 表示範囲内写真の差分更新最適化
- サムネイルのプリヒート改善
- 写真詳細画面のUI改善
- 地図初期表示の調整
- 空状態や権限拒否状態のUI改善
