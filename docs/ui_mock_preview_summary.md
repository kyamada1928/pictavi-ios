# UI確認モード / Mock Preview環境 実装サマリ

## 目的

MapAlbumのUI改善を効率化するため、実機の写真ライブラリに依存せずに、Xcode PreviewやSimulator上で主要画面を確認できるMock環境を追加した。

対象画面:

- OnboardingView
- MapScreen
- PhotoDetailView
- UI Debug Menu

本番のPhotoKit取得、MapKit表示、下部写真トレイ、写真詳細画面、端末内完結の方針は維持している。

## 追加した主なファイル

```text
MapAlbum/Utilities/
  DesignConstants.swift
  MockPhotoDataFactory.swift

MapAlbum/Views/
  UIDebugMenuView.swift
```

## 変更した主なファイル

```text
MapAlbum/Models/PhotoAssetItem.swift
MapAlbum/ViewModels/PhotoMapViewModel.swift
MapAlbum/Views/MapScreen.swift
MapAlbum/Views/PhotoThumbnailView.swift
MapAlbum/Views/PhotoDetailView.swift
MapAlbum/Views/OnboardingView.swift
MapAlbum/MapAlbumApp.swift
MapAlbum.xcodeproj/project.pbxproj
```

## Mockデータ

`MockPhotoDataFactory.swift` を追加した。

用意しているMock:

- `normal`: 大阪、京都、東京、海外旅行先を含む通常状態
- `few`: 少量写真
- `empty`: 0件
- `many`: 大阪、京都、東京、Paris、Seoul周辺に多数写真
- `detailPhoto`: 詳細画面Preview用写真

Mock写真は本物の `PHAsset` を持たない。
代わりに `PhotoAssetItem` に `mockTitle` と `mockHue` を持たせ、Preview用のダミーサムネイルや詳細画像を描画している。

## ViewModelのPreview対応

`PhotoMapViewModel` にPreview用の初期化口を追加した。

```swift
init(
    service: PhotoLibraryService = PhotoLibraryService(),
    previewPhotos: [PhotoAssetItem],
    visibleRegion: MKCoordinateRegion?,
    errorMessage: String? = nil
)
```

本番では従来通り `PhotoLibraryService` 経由でPhotoKitから写真を取得する。
PreviewやUI Debugでは `MockPhotoDataFactory.viewModel(...)` を使って、任意の写真一覧と表示範囲を注入する。

## PhotoAssetItemの変更

`PhotoAssetItem.asset` を `PHAsset?` に変更した。

本番写真:

- `asset` あり
- PhotoKitからサムネイル/詳細画像を取得

Mock写真:

- `asset` なし
- `mockTitle` / `mockHue` を使ってダミー画像を表示

`Hashable` と `Equatable` は引き続き `id` ベース。

## サムネイル/詳細画像のMock対応

`PhotoThumbnailView` は `PhotoAssetItem` を受け取るよう変更した。

- `photo.asset != nil`: `PHCachingImageManager` で実写真を表示
- `photo.asset == nil`: グラデーションとSF SymbolsでMockサムネイルを表示

`PhotoDetailView` も同様に、Mock写真の場合はダミーの大きな画像を表示する。

## Xcode Preview

`#Preview` ではなく `PreviewProvider` 形式で追加した。

理由:

- 実行環境でSwift Preview macroプラグインが不安定だった
- `PreviewProvider` の方がビルド確認に通りやすい

確認できるPreview:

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

### UIDebugMenuView

- UI Debug Menu

## UI Debug画面

`UIDebugMenuView.swift` を追加した。

Debugビルド限定で以下の画面へ遷移できる。

- OnboardingView
- MapScreen 通常状態
- MapScreen 写真0枚
- MapScreen 写真大量
- PhotoDetailView

`MapAlbumApp.swift` にDebug限定の入口ボタンを追加した。
Debugビルドでは右上に丸いボタンが表示され、タップするとUI Debug Menuがsheetで開く。

Releaseビルドでは `#if DEBUG` により入口もDebug画面も表示されない。

## UI調整用定数

`DesignConstants.swift` を追加した。

今後UI修正時に触る主な定数:

```swift
DesignConstants.Map.annotationThumbnailSize
DesignConstants.Map.annotationCornerRadius
DesignConstants.Map.annotationStrokeWidth

DesignConstants.Tray.thumbnailSize
DesignConstants.Tray.thumbnailCornerRadius
DesignConstants.Tray.horizontalPadding
DesignConstants.Tray.itemSpacing
DesignConstants.Tray.bottomPadding
DesignConstants.Tray.height
DesignConstants.Tray.emptyVerticalPadding

DesignConstants.Surface.cornerRadius
DesignConstants.Surface.statusHorizontalPadding
DesignConstants.Surface.statusTopPadding
DesignConstants.Surface.statusBottomPadding

DesignConstants.Detail.contentPadding
DesignConstants.Detail.contentSpacing
DesignConstants.Detail.mapHeight
DesignConstants.Detail.cornerRadius
```

特に下部写真トレイの見た目は `DesignConstants.Tray`、地図Annotationの見た目は `DesignConstants.Map` を触る。

## ビルド確認

以下を確認済み。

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

## 注意点

- Mock写真は本物のPhotoKitアクセスを行わない
- Mock写真の画像は実画像ではなくダミー描画
- UI Debug入口はDebugビルド限定
- ReleaseビルドではDebug入口は表示されない
- 現在地権限は追加していない
- `NSLocationWhenInUseUsageDescription` は追加していない
- サーバー、ログイン、DB保存は追加していない

## UI確認手順

### Xcode Preview

1. Xcodeで `MapScreen.swift`、`OnboardingView.swift`、`PhotoDetailView.swift`、`UIDebugMenuView.swift` のいずれかを開く
2. Canvasを表示する
3. Preview一覧から状態や端末サイズを切り替える

### Simulator / 実機 Debugビルド

1. Debug構成でRunする
2. 右上の丸いDebugボタンをタップする
3. UI Debug Menuから確認したい画面を開く
4. Safe Area、下部写真トレイ、Annotation、詳細画面の見た目を確認する

### 通常の実機確認

1. 実機でRunする
2. 写真アクセスを許可する
3. 位置情報付き写真がMap上に表示されることを確認する
4. 地図移動で下部トレイが更新されることを確認する
5. 写真タップで詳細画面へ遷移することを確認する

## 今後の改善候補

- UI Debug Menuに「権限拒否状態」のOnboardingを追加
- Limited Photos状態のMock UIを追加
- MapScreenのローディング状態Previewを追加
- 下部トレイを独立Viewへ切り出してPreviewしやすくする
- AnnotationデザインのバリエーションPreviewを追加
- ScreenshotテストやSnapshotテストの導入
