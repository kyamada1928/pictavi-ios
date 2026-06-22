import MapKit
import SwiftUI

struct MapScreen: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @State private var selectedPhoto: PhotoAssetItem?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(position: $viewModel.cameraPosition) {
                    ForEach(viewModel.annotationPhotos) { photo in
                        Annotation("", coordinate: photo.coordinate) {
                            PhotoThumbnailView(
                                photo: photo,
                                size: DesignConstants.Map.annotationThumbnailSize,
                                cornerRadius: DesignConstants.Map.annotationCornerRadius
                            )
                                .overlay {
                                    RoundedRectangle(cornerRadius: DesignConstants.Map.annotationCornerRadius)
                                        .stroke(
                                            viewModel.focusedPhoto?.id == photo.id ? .yellow : .white,
                                            lineWidth: viewModel.focusedPhoto?.id == photo.id ? 3 : DesignConstants.Map.annotationStrokeWidth
                                        )
                                }
                                .shadow(radius: 3, y: 2)
                                .onTapGesture {
                                    selectedPhoto = photo
                                }
                        }
                    }
                }
                .mapControls {
                    MapScaleView()
                    MapCompass()
                }
                .onMapCameraChange(frequency: .onEnd) { context in
                    viewModel.updateVisibleRegion(context.region)
                }
                .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    statusBar
                    photoTray
                }
                .background(.regularMaterial)
            }
            .navigationDestination(item: $selectedPhoto) { photo in
                PhotoDetailView(photo: photo)
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView("写真を読み込んでいます")
                        .padding(18)
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }

    private var statusBar: some View {
        HStack(spacing: 14) {
            Label("位置情報付き写真: \(viewModel.photos.count)枚", systemImage: "photo.on.rectangle")
            Label("この範囲: \(viewModel.visiblePhotos.count)枚", systemImage: "map")
            Spacer()
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.primary)
        .padding(.horizontal, DesignConstants.Surface.statusHorizontalPadding)
        .padding(.top, DesignConstants.Surface.statusTopPadding)
        .padding(.bottom, DesignConstants.Surface.statusBottomPadding)
    }

    private var photoTray: some View {
        Group {
            if viewModel.visiblePhotos.isEmpty {
                VStack(spacing: 6) {
                    Text(viewModel.errorMessage ?? "この範囲に写真はありません")
                        .font(.callout.weight(.semibold))
                    Text("地図を移動すると、この場所の写真に切り替わります。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignConstants.Tray.emptyVerticalPadding)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.visiblePhotos) { photo in
                            Button {
                                selectedPhoto = photo
                            } label: {
                                PhotoThumbnailView(
                                    photo: photo,
                                    size: DesignConstants.Tray.thumbnailSize,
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
                            .accessibilityLabel("写真の詳細を開く")
                        }
                    }
                    .padding(.horizontal, DesignConstants.Tray.horizontalPadding)
                    .padding(.bottom, DesignConstants.Tray.bottomPadding)
                }
                .frame(height: DesignConstants.Tray.height)
            }
        }
    }
}

#if DEBUG
struct MapScreen_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MapScreen()
                .environmentObject(MockPhotoDataFactory.viewModel())
                .previewDevice("iPhone SE (3rd generation)")
                .previewDisplayName("通常 - iPhone SE")

            MapScreen()
                .environmentObject(MockPhotoDataFactory.viewModel())
                .previewDevice("iPhone 15")
                .previewDisplayName("通常 - iPhone")

            MapScreen()
                .environmentObject(MockPhotoDataFactory.viewModel())
                .previewDevice("iPhone 15 Pro Max")
                .previewDisplayName("通常 - Pro Max")

            MapScreen()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.empty,
                        visibleRegion: MockPhotoDataFactory.kansaiRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("写真0枚")

            MapScreen()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.many,
                        visibleRegion: MockPhotoDataFactory.kansaiRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("写真大量")

            MapScreen()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.normal,
                        visibleRegion: MockPhotoDataFactory.kansaiRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("下部トレイあり")

            MapScreen()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.normal,
                        visibleRegion: MockPhotoDataFactory.emptyRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("下部トレイなし")
        }
    }
}
#endif
