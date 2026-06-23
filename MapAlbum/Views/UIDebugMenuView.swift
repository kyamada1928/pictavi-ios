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
                                    visibleRegion: MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 34.6937, longitude: 135.5023),
                                        span: MKCoordinateSpan(latitudeDelta: 0.18, longitudeDelta: 0.18)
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
