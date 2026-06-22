import SwiftUI

struct PhotoListView: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel

    let onSelectPhoto: (PhotoAssetItem) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 96), spacing: 12)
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
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("\(viewModel.photos.count)枚")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 16)

                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(viewModel.photos) { photo in
                                    Button {
                                        onSelectPhoto(photo)
                                    } label: {
                                        PhotoThumbnailView(
                                            photo: photo,
                                            size: 96,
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
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 16)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .navigationTitle("写真一覧")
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
