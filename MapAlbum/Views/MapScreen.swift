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
                    ForEach(viewModel.annotationItems) { item in
                        Annotation("", coordinate: item.coordinate) {
                            switch item {
                            case let .photo(photo):
                                MapPhotoAnnotationView(
                                    photo: photo,
                                    isFocused: viewModel.focusedPhoto?.id == photo.id
                                ) {
                                    detailPhoto = photo
                                }
                            case let .cluster(cluster):
                                MapPhotoClusterView(
                                    cluster: cluster,
                                    isFocused: cluster.contains(photoID: viewModel.focusedPhoto?.id)
                                ) {
                                    viewModel.focusOnCluster(cluster)
                                }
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
                    PhotoTrayView(
                        visiblePhotos: viewModel.visiblePhotos,
                        errorMessage: viewModel.errorMessage,
                        focusedPhotoID: viewModel.focusedPhoto?.id
                    ) { photo in
                        viewModel.focusOnPhotoLocation(photo)
                    }
                }
                .background(.regularMaterial)

                CurrentLocationButtonView(
                    isLoading: viewModel.isRequestingCurrentLocation,
                    bottomPanelHeight: bottomPanelHeight
                ) {
                    Task {
                        await viewModel.focusOnCurrentLocation()
                    }
                }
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
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 14) {
                Label(photoCountLabel, systemImage: "photo.on.rectangle")
                Label("この範囲: \(viewModel.visiblePhotos.count)枚", systemImage: "map")
                Spacer()
            }

            if viewModel.isPhotoFetchLimited {
                Text("上限\(DesignConstants.Performance.photoFetchLimit)件まで表示中")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.primary)
        .padding(.horizontal, DesignConstants.Surface.statusHorizontalPadding)
        .padding(.top, DesignConstants.Surface.statusTopPadding)
        .padding(.bottom, DesignConstants.Surface.statusBottomPadding)
    }

    private var photoCountLabel: String {
        if viewModel.isPhotoFetchLimited {
            return "位置情報付き写真: \(viewModel.photos.count)枚+"
        }

        return "位置情報付き写真: \(viewModel.photos.count)枚"
    }

    private var bottomPanelHeight: CGFloat {
        let limitedMessageHeight = viewModel.isPhotoFetchLimited
            ? DesignConstants.Surface.statusLimitedMessageExtraHeight
            : 0

        return DesignConstants.Tray.height
            + DesignConstants.Surface.statusEstimatedHeight
            + limitedMessageHeight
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
                .previewDisplayName("クラスタ通常")

            MapScreen()
                .environmentObject(
                    MockPhotoDataFactory.viewModel(
                        photos: MockPhotoDataFactory.annotationStress,
                        visibleRegion: MockPhotoDataFactory.clusterStressRegion
                    )
                )
                .previewDevice("iPhone 15")
                .previewDisplayName("クラスタ大量")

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

            MapScreen()
                .environmentObject(MockPhotoDataFactory.loadingLocationViewModel())
                .previewDevice("iPhone 15")
                .previewDisplayName("現在地取得中")
        }
    }
}
#endif
