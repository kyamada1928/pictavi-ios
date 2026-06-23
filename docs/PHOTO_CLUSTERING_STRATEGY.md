# Photo Clustering Strategy

## 目的

MapAlbumでは、位置情報付き写真を地図上にサムネイルAnnotationとして表示する。
写真数が増えると、全ての写真を個別Annotationとして表示した場合に以下の問題が起きる。

- 地図がサムネイルで埋まり、写真の分布が読み取りにくくなる
- SwiftUI MapのAnnotation描画負荷が高くなる
- 地図移動やズーム時の再描画が重くなる
- 下部写真トレイや写真一覧との体験差が分かりにくくなる

クラスタリングの目的は、地図の縮尺に応じて近い写真をまとめ、「どこにどれくらい写真があるか」を軽く把握できる状態にすること。
MVPではMapKit標準クラスタリングではなく、実装が読みやすく調整しやすい地理グリッド方式を採用している。

## 現在の実装

### 追加したモデル

#### `PhotoCluster`

実装ファイル:

- `MapAlbum/Models/PhotoCluster.swift`

役割:

- 複数の `PhotoAssetItem` をまとめたクラスタを表す
- クラスタの中心座標を保持する
- クラスタ内の代表写真を保持する
- クラスタ内写真数を保持する
- クラスタタップ時のズーム先として `boundingRegion` を保持する

代表写真は、クラスタ内で `creationDate` が新しい写真を優先して選ぶ。

#### `MapAnnotationItem`

実装ファイル:

- `MapAlbum/Models/MapAnnotationItem.swift`

役割:

- 地図上に表示するAnnotationを `photo` と `cluster` のどちらかとして扱う
- `MapScreen` が単体写真とクラスタを同じ `ForEach` で描画できるようにする
- 差分更新用の `updateSignature` を持つ

現在のケース:

```swift
enum MapAnnotationItem: Identifiable, Hashable {
    case photo(PhotoAssetItem)
    case cluster(PhotoCluster)
}
```

### クラスタ生成サービス

実装ファイル:

- `MapAlbum/Services/PhotoClusterService.swift`

`PhotoClusterService` は、表示対象の写真と現在の地図Regionから `MapAnnotationItem` を生成する。

現在の流れ:

1. `PhotoMapViewModel` が現在の地図範囲内にある写真を抽出する
2. `PhotoClusterService.makeAnnotationItems(from:region:focusedPhotoID:)` に渡す
3. 地図の `latitudeDelta` からグリッドサイズを決める
4. 写真の緯度経度をグリッドキーに変換する
5. 同じグリッドに入った写真が `minimumClusterCount` 以上なら `PhotoCluster` にする
6. 1枚だけなら `MapAnnotationItem.photo` として出す
7. 表示上限に合わせて `maxAnnotationItems` 件までに制限する

### グリッド方式

現在は地図のズーム量を `MKCoordinateRegion.span.latitudeDelta` で見て、以下のようにグリッド粒度を切り替える。

```swift
DesignConstants.Map.Cluster.gridScaleContinent
DesignConstants.Map.Cluster.gridScaleCountry
DesignConstants.Map.Cluster.gridScaleRegion
DesignConstants.Map.Cluster.gridScaleCity
DesignConstants.Map.Cluster.gridScaleArea
DesignConstants.Map.Cluster.gridScaleStreet
```

経度方向のグリッド幅は、緯度による距離差をある程度補正するため `cos(latitude)` を使って調整している。

この方式は実装が軽く、サーバーやDBなしで動かせる。
一方で、画面上のピクセル距離ではなく緯度経度ベースなので、ズーム境界や高緯度地域では見た目の調整が必要になる可能性がある。

## ViewModelでの扱い

実装ファイル:

- `MapAlbum/ViewModels/PhotoMapViewModel.swift`

主な状態:

```swift
@Published private(set) var annotationItems: [MapAnnotationItem] = []
```

以前の単体写真Annotation用配列ではなく、単体写真とクラスタをまとめた `annotationItems` をMap表示用の状態として持つ。

地図範囲が変わった時の流れ:

1. `updateVisibleMapRect(_:region:)` が呼ばれる
2. `updateVisiblePhotos()` で表示範囲内写真を抽出する
3. 下部トレイ用には `DesignConstants.Tray.maxVisiblePhotos` 件までを使う
4. 地図Annotation用には `PhotoClusterService` でクラスタリングする
5. `updateSignature` が変わった時だけ `annotationItems` を更新する

クラスタをタップした時:

```swift
func focusOnCluster(_ cluster: PhotoCluster)
```

このメソッドでクラスタの `boundingRegion` に地図をズームする。
ズーム先が小さくなりすぎないように、以下の最小値を使っている。

```swift
DesignConstants.Map.Cluster.minZoomLatitudeDelta
DesignConstants.Map.Cluster.minZoomLongitudeDelta
```

## MapScreenでの描画

実装ファイル:

- `MapAlbum/Views/MapScreen.swift`

`MapScreen` は `viewModel.annotationItems` を描画する。

単体写真:

- `MapPhotoAnnotationView`
- タップすると `PhotoDetailView` へ遷移

クラスタ:

- `MapPhotoClusterView`
- タップするとクラスタ範囲へズーム

描画の分岐:

```swift
switch item {
case let .photo(photo):
    MapPhotoAnnotationView(...)
case let .cluster(cluster):
    MapPhotoClusterView(...)
}
```

## Cluster UI

実装ファイル:

- `MapAlbum/Views/MapPhotoClusterView.swift`

現在の見た目:

- 代表写真サムネイル
- 写真束に見えるような背面レイヤー
- 右上に枚数バッジ
- 地図上でも見えるように白枠と影
- VoiceOver向けの `accessibilityLabel` / `accessibilityHint`

調整用定数:

```swift
DesignConstants.Map.Cluster.thumbnailSize
DesignConstants.Map.Cluster.cornerRadius
DesignConstants.Map.Cluster.strokeWidth
DesignConstants.Map.Cluster.stackOffset
DesignConstants.Map.Cluster.stackRotationDegrees
DesignConstants.Map.Cluster.shadowRadius
DesignConstants.Map.Cluster.badgeMinSize
DesignConstants.Map.Cluster.badgeHorizontalPadding
DesignConstants.Map.Cluster.badgeStrokeWidth
DesignConstants.Map.Cluster.badgeOffset
```

## パフォーマンス方針

### 入力写真数の上限

クラスタリング対象にする表示範囲内写真は、以下で制限している。

```swift
DesignConstants.Map.Cluster.maxInputPhotos = 1_000
```

これはPhotoKitから取得する写真上限とは別の制限。
地図の表示範囲内に大量の写真がある場合でも、クラスタリング処理が重くなりすぎないようにするための上限。

### Annotation表示上限

地図上に出すAnnotation item数は以下で制限している。

```swift
DesignConstants.Map.Cluster.maxAnnotationItems = 180
```

クラスタ化後の item 数に対する上限であり、単体写真とクラスタの合計数。
並び順は以下を優先している。

1. フォーカス中の写真を含む item
2. クラスタ内写真数が多い item
3. 代表写真の撮影日が新しい item
4. ID順

### Debugログ

`PhotoClusterService` では `PerformanceLogger` を使って以下をログに出している。

- クラスタリング候補写真数
- 生成されたAnnotation item数
- クラスタ数
- 使用したグリッドサイズ

今後、実機で重さを感じる場合はこのログを見ながら定数を調整する。

## Mock Preview / UI Debug

### Preview

`MapScreen` Previewで以下のクラスタ状態を確認できる。

- クラスタ通常
- クラスタ大量

### UI Debug Menu

Debugビルド限定の `UIDebugMenuView` に以下を追加している。

- `MapScreen クラスタ通常`
- `MapScreen クラスタ大量`
- `MapScreen クラスタズーム確認`

### Mockデータ

実装ファイル:

- `MapAlbum/Utilities/MockPhotoDataFactory.swift`

追加したRegion:

```swift
MockPhotoDataFactory.clusterStressRegion
```

大阪周辺の大量Mock写真を、クラスタ表示の確認に使う。

## 現在維持している既存機能

クラスタリング追加後も、以下の機能は維持している。

- PhotoKitによる位置情報付き写真取得
- MapKit / SwiftUI Map表示
- 単体写真Annotationタップで詳細画面表示
- クラスタタップで地図ズーム
- 下部写真トレイ
- 下部写真トレイから写真位置へのフォーカス
- 写真一覧
- 現在地ボタン
- Mock Preview
- UI Debug Menu
- サムネイルキャッシュ
- 端末内完結
- サーバーなし
- ログインなし
- DB保存なし

## 確認済みビルド

以下のビルドが成功している。

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

## 既知の制約

### 地理グリッド方式である

現在のクラスタリングは緯度経度ベースのグリッド方式。
画面上で近いかどうかを直接見ているわけではない。

そのため、以下のようなケースでは見た目が理想とずれる可能性がある。

- ズーム境界付近
- 高緯度地域
- 日付や旅行単位では近いが地理的には少し離れている写真
- グリッド境界をまたいで隣接している写真

### MapKit標準クラスタリングではない

SwiftUI MapのAnnotation表示に合わせて独自にクラスタを作っている。
UIKitの `MKMapView` / `MKAnnotationView` のクラスタリング機構は使っていない。

将来的により自然なクラスタリングやMapKit標準挙動が必要になった場合は、UIKit MapKitラッパーを検討する余地がある。

### クラスタの分割アニメーションはない

クラスタタップ時はズームするのみ。
クラスタが分割されるアニメーションや、クラスタ内写真のプレビュー表示は未実装。

### クラスタ内写真一覧はない

クラスタをタップしても写真一覧モーダルは出さない。
現在はクラスタ範囲へズームし、ズーム後に単体写真や小さいクラスタとして見る体験にしている。

### 日付や旅行単位は考慮していない

現在は位置だけでクラスタリングしている。
同じ場所に複数回訪問した写真は同じクラスタになりうる。

## 今後の改善候補

### 1. グリッドサイズの実機チューニング

まずは実機の写真ライブラリで以下を見る。

- 日本全体表示でクラスタが粗すぎないか
- 都市表示でクラスタが細かすぎないか
- 旅行先で写真密度が高い場所の見え方
- iPhone SE / 標準iPhone / Pro Maxでの見え方

主に調整する定数:

```swift
DesignConstants.Map.Cluster.gridScaleContinent
DesignConstants.Map.Cluster.gridScaleCountry
DesignConstants.Map.Cluster.gridScaleRegion
DesignConstants.Map.Cluster.gridScaleCity
DesignConstants.Map.Cluster.gridScaleArea
DesignConstants.Map.Cluster.gridScaleStreet
```

### 2. 画面密度ベースのクラスタリング

現在は緯度経度ベースだが、将来的には画面上の距離を基準にしたクラスタリングも検討する。

候補:

- `MKMapPoint` 距離ベースで一定距離以内をまとめる
- 画面幅と地図Regionからピクセル相当の距離を推定する
- Annotation同士が重なる時だけまとめる

### 3. クラスタタップ時の挙動改善

現在はクラスタ範囲へズームするだけ。
今後の候補:

- クラスタ内写真のミニトレイを一時表示する
- クラスタ内写真一覧をSheetで出す
- クラスタ内の代表写真を複数枚重ねて見せる
- ズーム後も同じ場所に大量写真がある場合の再タップ挙動を調整する

### 4. クラスタ代表写真の選び方

現在は撮影日時が新しい写真を代表にしている。

今後の候補:

- クラスタ中心に最も近い写真を代表にする
- お気に入り写真を優先する
- 人物やスクリーンショットを避ける
- 旅行単位や日付単位で代表写真を変える

### 5. クラスタ内枚数バッジの見た目

現在は赤いカプセル型バッジ。
地図背景や写真サムネイルによっては主張が強く見える可能性がある。

改善候補:

- ブランドカラーに寄せる
- 黒系半透明バッジにする
- 桁数が多い場合に `99+` 表示へ切り替える
- Dynamic Typeやアクセシビリティサイズで破綻しないようにする

### 6. Annotation表示上限との連携

現在はクラスタ化後の item 数を `maxAnnotationItems` で制限している。
表示上限に達した場合のUI表示はまだない。

今後の候補:

- Debugログに上限到達を明示する
- UI Debug画面で上限到達状態を確認できるようにする
- 表示上限に達した時はより粗いグリッドに自動調整する

### 7. 写真取得上限との連携

PhotoKitの写真取得上限については `docs/PHOTO_FETCH_STRATEGY.md` に整理済み。
クラスタリングは取得済み写真に対してのみ行われるため、取得上限に達している場合、地図上のクラスタも全写真を反映しているとは限らない。

今後、写真取得件数を段階的に増やす場合は、以下の関係を再確認する。

- PhotoKit取得上限
- クラスタリング入力上限
- Annotation表示上限
- 下部トレイ表示上限

### 8. ローカルインデックス導入後の再設計

将来的にDB保存や端末内インデックスを許可するフェーズでは、クラスタリングも再設計できる。

候補:

- 座標インデックスから表示範囲内写真だけを高速取得
- ズームレベル別に事前集計したクラスタを使う
- 年月フィルタや旅行単位と連動したクラスタを生成する

## 次に触るべきファイル

クラスタリングのロジックを調整する場合:

- `MapAlbum/Services/PhotoClusterService.swift`
- `MapAlbum/Utilities/DesignConstants.swift`

クラスタの見た目を調整する場合:

- `MapAlbum/Views/MapPhotoClusterView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`

クラスタタップ時の挙動を調整する場合:

- `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- `MapAlbum/Views/MapScreen.swift`

Mock / Debug確認状態を増やす場合:

- `MapAlbum/Utilities/MockPhotoDataFactory.swift`
- `MapAlbum/Views/UIDebugMenuView.swift`
- `MapAlbum/Views/MapScreen.swift`

## 追記ログ

### 2026-06-24

- `PhotoCluster` を追加
- `MapAnnotationItem` を追加
- `PhotoClusterService` を追加
- `MapPhotoClusterView` を追加
- `PhotoMapViewModel` に `annotationItems` と `focusOnCluster(_:)` を追加
- `MapScreen` で単体写真AnnotationとクラスタAnnotationを出し分け
- `DesignConstants.Map.Cluster` にクラスタ関連定数を追加
- Mock Preview / UI Debug Menuにクラスタ確認状態を追加
- Debug / Releaseビルド成功を確認

