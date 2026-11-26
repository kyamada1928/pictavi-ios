import MapKit
import SwiftUI

struct MapScreen: View {
    @EnvironmentObject private var viewModel: PhotoMapViewModel
    @ObservedObject private var scanBannerAd: ScanBannerAd = .shared
    @State private var detailPhoto: PhotoAssetItem?
    @State private var trayDetailPhoto: PhotoAssetItem?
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
                    if viewModel.loadMode == .quick1000, !viewModel.photos.isEmpty {
                        fullScanPrompt
                    }
                    PhotoTrayView(
                        visiblePhotos: viewModel.visiblePhotos,
                        errorMessage: viewModel.errorMessage,
                        focusedPhotoID: viewModel.focusedPhoto?.id,
                        onSelectPhotoLocation: { photo in
                            viewModel.focusOnPhotoLocation(photo)
                        },
                        onShowPhotoDetail: { photo in
                            trayDetailPhoto = photo
                        }
                    )
                    MapAdSlotView(isActive: !isScanSheetPresented)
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
            .sheet(item: $trayDetailPhoto) { photo in
                NavigationStack {
                    PhotoDetailView(photo: photo)
                }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView("写真を読み込んでいます")
                        .padding(18)
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .task {
                // Runs again when the map tab reappears; the view model moves only once per launch.
                await viewModel.moveToCurrentLocationOnLaunchIfAuthorized()
            }
            .onChange(of: viewModel.photos) { _, photos in
                // Close details of photos that are no longer accessible (e.g. removed from a Limited selection).
                let photoIDs = Set(photos.map(\.id))
                if let detailPhoto, !photoIDs.contains(detailPhoto.id) {
                    self.detailPhoto = nil
                }
                if let trayDetailPhoto, !photoIDs.contains(trayDetailPhoto.id) {
                    self.trayDetailPhoto = nil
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
                Label("この範囲: \(viewModel.visiblePhotoCount)枚", systemImage: "map")
                Spacer()
            }

            if viewModel.isPhotoFetchLimited {
                Text("上限\(DesignConstants.Performance.photoFetchLimit)件まで表示中")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if viewModel.authorizationStatus == .limited {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("現在選択されている写真だけを表示しています")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Button("選択を変更") {
                        viewModel.openLimitedPhotoPicker()
                    }
                    .font(.caption2.weight(.bold))
                }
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
            return String(localized: "位置情報付き写真: \(viewModel.photos.count)枚+")
        }

        return String(localized: "位置情報付き写真: \(viewModel.photos.count)枚")
    }

    private var fullScanPrompt: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("過去の写真も地図に表示しますか？")
                    .font(.footnote.weight(.semibold))
                Text("写真ライブラリ全体を端末内でスキャンします")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("全件スキャンを実行") {
                viewModel.startFullScan()
            }
            .font(.caption.weight(.bold))
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isFullScanInProgress)
        }
        .padding(.horizontal, DesignConstants.Surface.statusHorizontalPadding)
        .padding(.vertical, 10)
        .background(Color(.systemBackground).opacity(0.76))
    }

    private var bottomPanelHeight: CGFloat {
        let limitedMessageHeight = viewModel.isPhotoFetchLimited
            ? DesignConstants.Surface.statusLimitedMessageExtraHeight
            : 0

        return DesignConstants.Tray.height
            + DesignConstants.Surface.statusEstimatedHeight
            + (viewModel.loadMode == .quick1000 && !viewModel.photos.isEmpty ? 58 : 0)
            + limitedMessageHeight
            + (MapAdSlotView.isVisible(for: scanBannerAd.status) ? DesignConstants.ScanAd.mapSlotEstimatedHeight : 0)
    }

    private var isScanSheetPresented: Bool {
        viewModel.isFullScanInProgress || viewModel.isShowingFullScanResult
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
