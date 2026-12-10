#if DEBUG
import MapKit
import SwiftUI

struct UIDebugMenuView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Screens") {
                    NavigationLink("OnboardingView") {
                        OnboardingView()
                            .environmentObject(PhotoMapViewModel())
                    }

                    NavigationLink("MapScreen 通常状態") {
                        MapScreen()
                            .environmentObject(MockPhotoDataFactory.viewModel())
                    }

                    NavigationLink("MapScreen クラスタ通常") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.many,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion
                                )
                            )
                    }

                    NavigationLink("MapScreen 写真0枚") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.empty,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion
                                )
                            )
                    }

                    NavigationLink("MapScreen 写真大量") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.many,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion
                                )
                            )
                    }

                    NavigationLink("MapScreen Annotation上限確認") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.annotationStress,
                                    visibleRegion: MockPhotoDataFactory.clusterStressRegion
                                )
                            )
                    }

                    NavigationLink("MapScreen クラスタ大量") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.annotationStress,
                                    visibleRegion: MockPhotoDataFactory.clusterStressRegion
                                )
                            )
                    }

                    NavigationLink("MapScreen クラスタズーム確認") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.annotationStress,
                                    visibleRegion: MKCoordinateRegion(
                                        center: MockPhotoDataFactory.clusterStressRegion.center,
                                        span: MKCoordinateSpan(latitudeDelta: 1.0, longitudeDelta: 1.0)
                                    )
                                )
                            )
                    }

                    NavigationLink("MapScreen 写真取得上限表示") {
                        MapScreen()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.many,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion,
                                    isPhotoFetchLimited: true
                                )
                            )
                    }

                    NavigationLink("MapScreen 現在地エラー") {
                        LocationErrorDebugMapScreen()
                    }

                    NavigationLink("MapScreen 現在地取得中") {
                        MapScreen()
                            .environmentObject(MockPhotoDataFactory.loadingLocationViewModel())
                    }

                    NavigationLink("PhotoListView 通常状態") {
                        PhotoListView()
                            .environmentObject(MockPhotoDataFactory.viewModel())
                    }

                    NavigationLink("PhotoListView 写真0枚") {
                        PhotoListView()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.empty,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion
                                )
                            )
                    }

                    NavigationLink("PhotoListView 写真大量") {
                        PhotoListView()
                            .environmentObject(
                                MockPhotoDataFactory.viewModel(
                                    photos: MockPhotoDataFactory.many,
                                    visibleRegion: MockPhotoDataFactory.kansaiRegion
                                )
                            )
                    }

                    NavigationLink("PhotoDetailView") {
                        PhotoDetailView(photo: MockPhotoDataFactory.detailPhoto)
                    }

                    NavigationLink("PhotoLoadModeSettingsView") {
                        PhotoLoadModeSettingsView()
                            .environmentObject(MockPhotoDataFactory.viewModel())
                    }

                    NavigationLink("FullScanProgressView") {
                        FullScanProgressView(
                            progress: PhotoScanProgress(
                                scannedCount: 4_200,
                                totalCount: 12_430,
                                locatedPhotoCount: 1_230
                            ),
                            onCancel: {}
                        )
                    }
                }
            }
            .navigationTitle("UI Debug")
        }
    }
}

private struct LocationErrorDebugMapScreen: View {
    @StateObject private var viewModel = MockPhotoDataFactory.viewModel()

    var body: some View {
        MapScreen()
            .environmentObject(viewModel)
            .task {
                viewModel.simulateLocationDeniedForPreview()
            }
    }
}

struct UIDebugMenuView_Previews: PreviewProvider {
    static var previews: some View {
        UIDebugMenuView()
            .previewDisplayName("UI Debug Menu")
    }
}
#endif
