import SwiftUI

struct PhotoTrayView: View {
    let visiblePhotos: [PhotoAssetItem]
    let errorMessage: String?
    let focusedPhotoID: String?
    let onSelectPhotoLocation: (PhotoAssetItem) -> Void
    let onShowPhotoDetail: (PhotoAssetItem) -> Void

    init(
        visiblePhotos: [PhotoAssetItem],
        errorMessage: String?,
        focusedPhotoID: String?,
        onSelectPhotoLocation: @escaping (PhotoAssetItem) -> Void,
        onShowPhotoDetail: @escaping (PhotoAssetItem) -> Void = { _ in }
    ) {
        self.visiblePhotos = visiblePhotos
        self.errorMessage = errorMessage
        self.focusedPhotoID = focusedPhotoID
        self.onSelectPhotoLocation = onSelectPhotoLocation
        self.onShowPhotoDetail = onShowPhotoDetail
    }

    var body: some View {
        Group {
            if visiblePhotos.isEmpty {
                emptyState
            } else {
                trayContent
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            (errorMessage.map { Text($0) } ?? Text("この範囲に写真はありません"))
                .font(.callout.weight(.semibold))
            Text("地図を移動すると、この場所周辺の写真に切り替わります。")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DesignConstants.Tray.emptyVerticalPadding)
    }

    private var trayContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignConstants.Tray.itemSpacing) {
                    ForEach(visiblePhotos) { photo in
                        PhotoThumbnailView(
                            photo: photo,
                            size: DesignConstants.Tray.thumbnailSize,
                            cornerRadius: DesignConstants.Tray.thumbnailCornerRadius
                        )
                        .overlay {
                            if focusedPhotoID == photo.id {
                                RoundedRectangle(cornerRadius: DesignConstants.Tray.thumbnailCornerRadius)
                                    .stroke(.yellow, lineWidth: 3)
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: DesignConstants.Tray.thumbnailCornerRadius))
                        .onTapGesture {
                            onSelectPhotoLocation(photo)
                        }
                        .onLongPressGesture {
                            onShowPhotoDetail(photo)
                        }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityLabel("撮影地点へ移動")
                        .accessibilityHint("長押しすると写真詳細を表示します")
                        .accessibilityAction(named: "写真詳細を表示") {
                            onShowPhotoDetail(photo)
                        }
                    }
                }
                .padding(.horizontal, DesignConstants.Tray.horizontalPadding)
                .padding(.bottom, DesignConstants.Tray.bottomPadding)
            }
        }
        .frame(height: DesignConstants.Tray.height)
    }
}
