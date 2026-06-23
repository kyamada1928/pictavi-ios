import CoreLocation
import Foundation
import MapKit

struct PhotoCluster: Identifiable, Hashable {
    let id: String
    let photos: [PhotoAssetItem]
    let coordinate: CLLocationCoordinate2D
    let representativePhoto: PhotoAssetItem
    let count: Int
    let boundingRegion: MKCoordinateRegion

    init(id: String, photos: [PhotoAssetItem]) {
        precondition(!photos.isEmpty, "PhotoCluster requires at least one photo")

        self.id = id
        self.photos = photos
        self.representativePhoto = photos.sorted { lhs, rhs in
            switch (lhs.creationDate, rhs.creationDate) {
            case let (lhsDate?, rhsDate?):
                return lhsDate > rhsDate
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                return lhs.id < rhs.id
            }
        }.first!
        self.count = photos.count
        self.coordinate = Self.centerCoordinate(for: photos)
        self.boundingRegion = Self.boundingRegion(for: photos)
    }

    static func == (lhs: PhotoCluster, rhs: PhotoCluster) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    func contains(photoID: String?) -> Bool {
        guard let photoID else { return false }
        return photos.contains { $0.id == photoID }
    }

    private static func centerCoordinate(for photos: [PhotoAssetItem]) -> CLLocationCoordinate2D {
        let points = photos.map { MKMapPoint($0.coordinate) }
        let x = points.reduce(0) { $0 + $1.x } / Double(points.count)
        let y = points.reduce(0) { $0 + $1.y } / Double(points.count)
        return MKMapPoint(x: x, y: y).coordinate
    }

    private static func boundingRegion(for photos: [PhotoAssetItem]) -> MKCoordinateRegion {
        let points = photos.map { MKMapPoint($0.coordinate) }
        let minX = points.map(\.x).min() ?? 0
        let maxX = points.map(\.x).max() ?? minX
        let minY = points.map(\.y).min() ?? 0
        let maxY = points.map(\.y).max() ?? minY

        let minimumSize = MKMapSize(width: 800, height: 800)
        let size = MKMapSize(
            width: max(maxX - minX, minimumSize.width),
            height: max(maxY - minY, minimumSize.height)
        )
        let origin = MKMapPoint(
            x: minX - max((size.width - (maxX - minX)) / 2, 0),
            y: minY - max((size.height - (maxY - minY)) / 2, 0)
        )
        let rect = MKMapRect(origin: origin, size: size)
        let paddedRect = rect.insetBy(
            dx: -rect.width * DesignConstants.Map.Cluster.zoomInPaddingMultiplier,
            dy: -rect.height * DesignConstants.Map.Cluster.zoomInPaddingMultiplier
        )

        return MKCoordinateRegion(paddedRect)
    }
}
