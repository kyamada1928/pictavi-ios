import SwiftUI

struct PhotoTrayView: View {
    let visiblePhotos: [PhotoAssetItem]
    let errorMessage: String?
    let focusedPhotoID: String?
    let onSelectPhotoLocation: (PhotoAssetItem) -> Void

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
            Text(errorMessage ?? "この範囲に写真はありません")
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
            Label("写真をタップすると撮影地点へ移動", systemImage: "scope")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, DesignConstants.Tray.horizontalPadding)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignConstants.Tray.itemSpacing) {
                    ForEach(visiblePhotos) { photo in
                        Button {
                            onSelectPhotoLocation(photo)
                        } label: {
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
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("撮影地点へ移動")
                    }
                }
                .padding(.horizontal, DesignConstants.Tray.horizontalPadding)
                .padding(.bottom, DesignConstants.Tray.bottomPadding)
            }
        }
        .frame(height: DesignConstants.Tray.height)
    }
}
