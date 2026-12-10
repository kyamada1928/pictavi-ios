import SwiftUI

struct PhotoListView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @State private var scrubberProgress: CGFloat = 0

    let onSelectPhoto: (PhotoAssetItem) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: DesignConstants.PhotoList.thumbnailSize), spacing: DesignConstants.PhotoList.gridSpacing)
    ]

    init(onSelectPhoto: @escaping (PhotoAssetItem) -> Void = { _ in }) {
        self.onSelectPhoto = onSelectPhoto
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.photos.isEmpty {
                    emptyState
                } else {
                    photoGrid
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .navigationTitle("写真一覧")
        }
    }

    private var photoGrid: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .trailing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Color.clear
                            .frame(height: 0)
                            .id(PhotoListScrollTarget.top)

                        Text("\(viewModel.photos.count)枚")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, DesignConstants.PhotoList.horizontalPadding)

                        LazyVGrid(columns: columns, spacing: DesignConstants.PhotoList.gridSpacing) {
                            ForEach(viewModel.photos) { photo in
                                Button {
                                    onSelectPhoto(photo)
                                } label: {
                                    PhotoThumbnailView(
                                        photo: photo,
                                        size: DesignConstants.PhotoList.thumbnailSize,
                                        cornerRadius: DesignConstants.Tray.thumbnailCornerRadius
                                    )
                                    .overlay {
                                        if viewModel.focusedPhoto?.id == photo.id {
                                            RoundedRectangle(cornerRadius: DesignConstants.Tray.thumbnailCornerRadius)
                                                .stroke(.yellow, lineWidth: 3)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("写真を地図で表示")
                            }
                        }
                        .padding(.horizontal, DesignConstants.PhotoList.horizontalPadding)

                        Color.clear
                            .frame(height: 0)
                            .id(PhotoListScrollTarget.bottom)
                    }
                    .padding(.vertical, DesignConstants.PhotoList.verticalPadding)
                }

                if viewModel.photos.count >= DesignConstants.PhotoList.quickScrollThreshold {
                    PhotoListScrubberView(progress: $scrubberProgress) { progress in
                        scrollToProgress(progress, proxy: proxy)
                    }
                }
            }
        }
    }

    private func scrollToProgress(_ progress: CGFloat, proxy: ScrollViewProxy) {
        guard !viewModel.photos.isEmpty else { return }

        let clampedProgress = min(max(progress, 0), 1)
        let maxIndex = viewModel.photos.count - 1
        let index = min(max(Int((CGFloat(maxIndex) * clampedProgress).rounded()), 0), maxIndex)
        let anchor: UnitPoint

        switch clampedProgress {
        case 0:
            anchor = .top
        case 1:
            anchor = .bottom
        default:
            anchor = .center
        }

        withAnimation(.easeInOut(duration: 0.18)) {
            proxy.scrollTo(viewModel.photos[index].id, anchor: anchor)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("位置情報付き写真はありません")
                .font(.headline)

            Text("写真ライブラリ内に撮影場所を持つ写真があると、ここに表示されます。")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }
}

private enum PhotoListScrollTarget: Hashable {
    case top
    case bottom
}

private struct PhotoListScrubberView: View {
    @Binding var progress: CGFloat
    let onScrub: (CGFloat) -> Void

    var body: some View {
        GeometryReader { geometry in
            let height = max(geometry.size.height, DesignConstants.PhotoList.scrubberMinimumHeight)
            let travelHeight = max(height - DesignConstants.PhotoList.scrubberThumbHeight, 1)
            let thumbOffset = travelHeight * progress

            ZStack(alignment: .top) {
                Capsule()
                    .fill(.regularMaterial)
                    .frame(
                        width: DesignConstants.PhotoList.scrubberTrackWidth,
                        height: height
                    )
                    .overlay {
                        Capsule()
                            .stroke(Color.accentColor.opacity(0.24), lineWidth: 1)
                    }

                Capsule()
                    .fill(Color.accentColor.opacity(0.92))
                    .frame(
                        width: DesignConstants.PhotoList.scrubberWidth,
                        height: DesignConstants.PhotoList.scrubberThumbHeight
                    )
                    .shadow(radius: DesignConstants.PhotoList.scrubberShadowRadius, y: 2)
                    .offset(y: thumbOffset)
            }
            .frame(width: DesignConstants.PhotoList.scrubberWidth, height: height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let nextProgress = min(max(value.location.y / height, 0), 1)
                        progress = nextProgress
                        onScrub(nextProgress)
                    }
            )
            .accessibilityElement()
            .accessibilityLabel("写真一覧の移動バー")
            .accessibilityValue("\(Int(progress * 100))パーセント")
            .accessibilityHint("上下にドラッグすると一覧の位置を大まかに移動します")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    progress = min(progress + 0.1, 1)
                case .decrement:
                    progress = max(progress - 0.1, 0)
                @unknown default:
                    break
                }

                onScrub(progress)
            }
        }
        .frame(width: DesignConstants.PhotoList.scrubberWidth)
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(.vertical, DesignConstants.PhotoList.scrubberVerticalPadding)
        .padding(.trailing, DesignConstants.PhotoList.scrubberTrailingPadding)
    }
}

#if DEBUG
struct PhotoListView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            PhotoListView()
                .environmentObject(MockPhotoDataFactory.viewModel())
                .previewDevice("iPhone 15")
                .previewDisplayName("通常状態")

            PhotoListView()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.empty,
                        visibleRegion: MockPhotoDataFactory.kansaiRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("写真0枚")

            PhotoListView()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.many,
                        visibleRegion: MockPhotoDataFactory.kansaiRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("写真大量")
        }
    }
}
#endif
