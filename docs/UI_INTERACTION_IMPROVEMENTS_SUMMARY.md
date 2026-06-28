# UI Interaction Improvements Summary

Last updated: 2026-06-28

このドキュメントは、MemoryMap の実機確認をもとに行った UI / 操作改善の実装内容を継続的に記録するためのサマリです。

## 目的

- 実機で見つかった見た目・操作性の違和感を改善する
- 地図画面、下部トレイ、写真一覧、写真詳細確認の体験を軽くする
- 今後の UI 調整時に、どのファイル・定数を触ればよいか分かる状態にする

## 実装済み内容

### 1. 地図クラスタ数バッジの色調整

実機画面で、写真クラスタ右上の件数バッジが強い赤で目立ちすぎていたため、より目に優しいティール系の色へ変更しました。

- 変更前:
  - `.background(.red)`
- 変更後:
  - `DesignConstants.Map.Cluster.badgeBackgroundColor`

関連ファイル:

- `MapAlbum/Views/MapPhotoClusterView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`

### 2. 現在地ボタンの見た目改善

「現在地」ラベルは画面上の情報量を増やしていたため削除し、代わりに丸型ボタン自体を強調しました。

実装内容:

- visible な「現在地」テキストを削除
- ボタンサイズを拡大
- アクセント色の縁取りを追加
- 内側に薄いアクセント色を追加
- 影を少し強めて地図上で見つけやすく調整
- accessibility label / hint は維持

関連ファイル:

- `MapAlbum/Views/CurrentLocationButtonView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`

### 3. 下部トレイの説明文削除

下部写真トレイに表示していた「写真をタップすると撮影地点へ移動」の文言を削除しました。

理由:

- 実機画面で情報量が多く見えた
- トレイ内の写真をより主役にしたい
- タップ操作は使いながら自然に理解できる想定

関連ファイル:

- `MapAlbum/Views/PhotoTrayView.swift`

### 4. 起動時ローンチ画面の追加

アプリ起動時に暫定の SwiftUI ローンチ画面を表示するようにしました。

実装内容:

- `LaunchScreenView.swift` を追加
- 起動直後に `MemoryMap` とコンセプト文を表示
- 約 0.85 秒後にフェードアウト
- デザイン詳細は後で詰める前提

関連ファイル:

- `MapAlbum/MapAlbumApp.swift`
- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum.xcodeproj/project.pbxproj`

### 5. 写真一覧の大まか移動 UI

写真一覧で大量の写真がある場合、通常スクロールだけでは移動が大変なため、右端にドラッグ操作できるスクラブバーを追加しました。

実装内容:

- 写真が一定数以上ある場合のみ表示
- 右端の縦バーを上下にドラッグすると、一覧内の大まかな位置へ移動
- 上端は一覧前半、中央は中央付近、下端は後半へ移動
- VoiceOver 向けに adjustable action を追加

以前検討した内容:

- 先頭 / 中央 / 最下部へ移動する丸ボタンを一度追加
- その後、より直感的な端のバー操作へ置き換え

関連ファイル:

- `MapAlbum/Views/PhotoListView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`

### 6. 下部トレイ長押しで写真詳細表示

下部トレイの写真を長押ししたときに、写真詳細を表示できるようにしました。

実装内容:

- トレイ写真のタップ:
  - 従来通り撮影地点へ地図移動
- トレイ写真の長押し:
  - 写真詳細を表示
- Annotation タップの詳細表示は従来の Navigation 遷移を維持

関連ファイル:

- `MapAlbum/Views/PhotoTrayView.swift`
- `MapAlbum/Views/MapScreen.swift`

### 7. 長押し詳細をポップアップ表示へ変更

当初、トレイ長押しは通常の画面遷移で詳細を表示していました。
地図の文脈を残したまま確認できる方が自然なため、シート表示へ変更しました。

実装内容:

- `trayDetailPhoto` 用の状態を追加
- 下部トレイ長押し時は `.sheet` で `PhotoDetailView` を表示
- `NavigationStack` で包み、詳細画面のナビゲーション表示を維持

関連ファイル:

- `MapAlbum/Views/MapScreen.swift`

### 8. 長押し詳細ポップアップの表示領域拡大

実機確認で、詳細シートが画面中央くらいまでしか表示されず、写真詳細を見るには狭かったため、表示領域を拡大しました。

実装内容:

- 変更前:
  - `.presentationDetents([.medium, .large])`
- 変更後:
  - `.presentationDetents([.large])`

これにより、長押し詳細は最初から大きな表示領域で開きます。

関連ファイル:

- `MapAlbum/Views/MapScreen.swift`

## 主な変更ファイル

- `MapAlbum.xcodeproj/project.pbxproj`
- `MapAlbum/MapAlbumApp.swift`
- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/Views/CurrentLocationButtonView.swift`
- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Views/MapPhotoClusterView.swift`
- `MapAlbum/Views/MapScreen.swift`
- `MapAlbum/Views/PhotoListView.swift`
- `MapAlbum/Views/PhotoTrayView.swift`
- `IMPLEMENTATION_REPORT.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`

## UI 調整時に触る主な定数

### 地図クラスタ

- `DesignConstants.Map.Cluster.badgeBackgroundColor`
- `DesignConstants.Map.Cluster.badgeMinSize`
- `DesignConstants.Map.Cluster.badgeOffset`
- `DesignConstants.Map.Cluster.thumbnailSize`
- `DesignConstants.Map.Cluster.cornerRadius`

### 現在地ボタン

- `DesignConstants.LocationButton.size`
- `DesignConstants.LocationButton.iconSize`
- `DesignConstants.LocationButton.backgroundOpacity`
- `DesignConstants.LocationButton.innerAccentOpacity`
- `DesignConstants.LocationButton.borderOpacity`
- `DesignConstants.LocationButton.shadowRadius`

### 写真一覧

- `DesignConstants.PhotoList.quickScrollThreshold`
- `DesignConstants.PhotoList.scrubberWidth`
- `DesignConstants.PhotoList.scrubberTrackWidth`
- `DesignConstants.PhotoList.scrubberThumbHeight`
- `DesignConstants.PhotoList.scrubberVerticalPadding`
- `DesignConstants.PhotoList.scrubberTrailingPadding`

### ローンチ画面

- `DesignConstants.Launch.displayNanoseconds`
- `DesignConstants.Launch.iconSize`
- `DesignConstants.Launch.symbolSize`
- `DesignConstants.Launch.iconCornerRadius`
- `DesignConstants.Launch.iconBackgroundOpacity`

## 確認済み内容

以下のビルド確認を実施済みです。

```sh
xcodebuild -project MapAlbum.xcodeproj \
  -scheme MapAlbum \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  build
```

結果:

- Debug simulator build: passed

## 既知の制約

- ローンチ画面のデザインは暫定です。
- 写真一覧スクラブバーは、手動スクロール位置とバー位置の完全同期はまだ行っていません。
- 写真一覧スクラブバーには、ドラッグ中の年月・枚数プレビューはまだありません。
- 長押し詳細シートは `.large` 固定です。必要であれば `.fraction(0.85)` などのカスタム高さも検討できます。

## 次に検討したい改善

- 写真一覧スクラブ中に「撮影年月」や「何枚目付近」を表示する
- 写真一覧を年月ごとにジャンプできるようにする
- ローンチ画面の正式デザインを決める
- 長押し詳細シートの高さを実機で再確認する
- スクラブバーの視認性・操作しやすさを iPhone SE / 標準 iPhone / Pro Max で確認する
