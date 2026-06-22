import MapKit
import SwiftUI

struct MapScreen: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @State private var detailPhoto: PhotoAssetItem?
    @State private var isShowingLocationError = false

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
                                            isFocused(photo) ? .yellow : .white,
                                            lineWidth: isFocused(photo) ? 3 : DesignConstants.Map.annotationStrokeWidth
                                        )
                                }
                                .scaleEffect(isFocused(photo) ? DesignConstants.Map.focusedAnnotationScale : 1)
                                .shadow(radius: 3, y: 2)
                                .onTapGesture {
                                    detailPhoto = photo
                                }
                        }
                    }
                }
                .mapControls {
                    MapScaleView()
                    MapCompass()
                }
                .onMapCameraChange(frequency: .onEnd) { context in
                    viewModel.updateVisibleMapRect(context.rect, region: context.region)
                }
                .ignoresSafeArea(edges: .top)

                VStack(spacing: 0) {
                    statusBar
                    photoTray
                }
                .background(.regularMaterial)

                locationButton
            }
            .navigationDestination(item: $detailPhoto) { photo in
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
            .onChange(of: viewModel.locationErrorMessage) { _, message in
                isShowingLocationError = message != nil
            }
            .alert("現在地を取得できません", isPresented: $isShowingLocationError) {
                Button("設定を開く") {
                    viewModel.openLocationSettings()
                }
                Button("OK", role: .cancel) {
                    viewModel.clearLocationError()
                }
            } message: {
                Text(viewModel.locationErrorMessage ?? "")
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
                    Text("地図を移動すると、この場所周辺の写真に切り替わります。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignConstants.Tray.emptyVerticalPadding)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Label("写真をタップすると撮影地点へ移動", systemImage: "scope")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, DesignConstants.Tray.horizontalPadding)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DesignConstants.Tray.itemSpacing) {
                            ForEach(viewModel.visiblePhotos) { photo in
                                Button {
                                    viewModel.focusOnPhotoLocation(photo)
                                } label: {
                                    PhotoThumbnailView(
                                        photo: photo,
                                        size: DesignConstants.Tray.thumbnailSize,
                                        cornerRadius: DesignConstants.Tray.thumbnailCornerRadius
                                    )
                                    .overlay {
                                        if isFocused(photo) {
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
    }

    private var locationButton: some View {
        VStack {
            Spacer()

            HStack {
                Spacer()

                Button {
                    Task {
                        await viewModel.focusOnCurrentLocation()
                    }
                } label: {
                    Image(systemName: viewModel.isRequestingCurrentLocation ? "location" : "location.fill")
                        .font(.headline)
                        .frame(width: DesignConstants.LocationButton.size, height: DesignConstants.LocationButton.size)
                        .background(.regularMaterial)
                        .clipShape(Circle())
                        .shadow(
                            radius: DesignConstants.LocationButton.shadowRadius,
                            y: DesignConstants.LocationButton.shadowYOffset
                        )
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isRequestingCurrentLocation)
                .padding(.trailing, DesignConstants.LocationButton.trailingPadding)
                .padding(.bottom, DesignConstants.Tray.height + DesignConstants.LocationButton.bottomPadding)
                .accessibilityLabel("現在地へ移動")
            }
        }
    }

    private func isFocused(_ photo: PhotoAssetItem) -> Bool {
        viewModel.focusedPhoto?.id == photo.id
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
