import CoreLocation
import Foundation
import Photos

struct PhotoIndexRecord: Codable, Hashable {
    let assetLocalIdentifier: String
    let creationDate: Date?
    let latitude: CLLocationDegrees
    let longitude: CLLocationDegrees
    let mediaType: String
    let lastIndexedAt: Date

    init(asset: PHAsset, lastIndexedAt: Date = Date()) {
        self.assetLocalIdentifier = asset.localIdentifier
        self.creationDate = asset.creationDate
        self.latitude = asset.location?.coordinate.latitude ?? 0
        self.longitude = asset.location?.coordinate.longitude ?? 0
        self.mediaType = Self.mediaTypeString(for: asset.mediaType)
        self.lastIndexedAt = lastIndexedAt
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    private static func mediaTypeString(for mediaType: PHAssetMediaType) -> String {
        switch mediaType {
        case .image:
            return "image"
        case .video:
            return "video"
        case .audio:
            return "audio"
        case .unknown:
            fallthrough
        @unknown default:
            return "unknown"
        }
    }
}
