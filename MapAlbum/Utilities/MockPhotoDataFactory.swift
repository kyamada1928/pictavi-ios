import CoreLocation
import Foundation
import MapKit

enum MockPhotoDataFactory {
    static let kansaiRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 34.82, longitude: 135.62),
        span: MKCoordinateSpan(latitudeDelta: 1.2, longitudeDelta: 1.4)
    )

    static let tokyoRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.68, longitude: 139.76),
        span: MKCoordinateSpan(latitudeDelta: 0.45, longitudeDelta: 0.45)
    )

    static let emptyRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 43.06, longitude: 141.35),
        span: MKCoordinateSpan(latitudeDelta: 0.6, longitudeDelta: 0.6)
    )

    static let clusterStressRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 34.6937, longitude: 135.5023),
        span: MKCoordinateSpan(latitudeDelta: 0.18, longitudeDelta: 0.18)
    )

    static var normal: [PhotoAssetItem] {
        makeItems(points: [
            ("Osaka Castle", 34.6873, 135.5262),
            ("Dotonbori", 34.6687, 135.5010),
            ("Umeda", 34.7055, 135.4983),
            ("Arashiyama", 35.0094, 135.6668),
            ("Kiyomizu", 34.9949, 135.7850),
            ("Fushimi Inari", 34.9671, 135.7727),
            ("Shibuya", 35.6595, 139.7005),
            ("Asakusa", 35.7148, 139.7967),
            ("Eiffel Tower", 48.8584, 2.2945),
            ("Singapore", 1.2834, 103.8607)
        ])
    }

    static var few: [PhotoAssetItem] {
        Array(normal.prefix(3))
    }

    static var empty: [PhotoAssetItem] {
        []
    }

    static var many: [PhotoAssetItem] {
        var result: [PhotoAssetItem] = []
        let anchors = [
            ("Osaka", 34.6937, 135.5023),
            ("Kyoto", 35.0116, 135.7681),
            ("Tokyo", 35.6762, 139.6503),
            ("Paris", 48.8566, 2.3522),
            ("Seoul", 37.5665, 126.9780)
        ]

        for index in 0..<160 {
            let anchor = anchors[index % anchors.count]
            let row = Double(index / anchors.count)
            let offsetA = (Double(index % 9) - 4) * 0.012
            let offsetB = (row.truncatingRemainder(dividingBy: 9) - 4) * 0.012
            result.append(
                mockItem(
                    id: "mock-many-\(index)",
                    title: "\(anchor.0) \(index + 1)",
                    latitude: anchor.1 + offsetA,
                    longitude: anchor.2 + offsetB,
                    daysAgo: index,
                    hue: Double(index % 12) / 12
                )
            )
        }

        return result
    }

    static var annotationStress: [PhotoAssetItem] {
        var result: [PhotoAssetItem] = []
        let center = (latitude: 34.6937, longitude: 135.5023)

        for index in 0..<650 {
            let row = Double(index / 26)
            let column = Double(index % 26)
            let latitudeOffset = (row - 12) * 0.004
            let longitudeOffset = (column - 13) * 0.004

            result.append(
                mockItem(
                    id: "mock-stress-\(index)",
                    title: "Stress \(index + 1)",
                    latitude: center.latitude + latitudeOffset,
                    longitude: center.longitude + longitudeOffset,
                    daysAgo: index % 365,
                    hue: Double(index % 16) / 16
                )
            )
        }

        return result
    }

    static var detailPhoto: PhotoAssetItem {
        normal.first ?? mockItem(
            id: "mock-detail",
            title: "Osaka Castle",
            latitude: 34.6873,
            longitude: 135.5262,
            daysAgo: 1,
            hue: 0.08
        )
    }

    @MainActor
    static func viewModel(
        photos: [PhotoAssetItem] = normal,
        visibleRegion: MKCoordinateRegion? = kansaiRegion,
        errorMessage: String? = nil,
        isPhotoFetchLimited: Bool = false
    ) -> PhotoMapViewModel {
        PhotoMapViewModel(
            previewPhotos: photos,
            visibleRegion: visibleRegion,
            errorMessage: errorMessage,
            isPhotoFetchLimited: isPhotoFetchLimited
        )
    }

    #if DEBUG
    @MainActor
    static func loadingLocationViewModel() -> PhotoMapViewModel {
        let viewModel = self.viewModel()
        viewModel.simulateCurrentLocationLoadingForPreview()
        return viewModel
    }
    #endif

    private static func makeItems(points: [(String, Double, Double)]) -> [PhotoAssetItem] {
        points.enumerated().map { index, point in
            mockItem(
                id: "mock-\(index)",
                title: point.0,
                latitude: point.1,
                longitude: point.2,
                daysAgo: index,
                hue: Double(index % 10) / 10
            )
        }
    }

    private static func mockItem(
        id: String,
        title: String,
        latitude: Double,
        longitude: Double,
        daysAgo: Int,
        hue: Double
    ) -> PhotoAssetItem {
        PhotoAssetItem(
            id: id,
            coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            creationDate: Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()),
            mockTitle: title,
            mockHue: hue
        )
    }
}
