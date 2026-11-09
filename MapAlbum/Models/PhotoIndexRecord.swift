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

    init(
        assetLocalIdentifier: String,
        creationDate: Date?,
        latitude: CLLocationDegrees,
        longitude: CLLocationDegrees,
        mediaType: String = "image",
        lastIndexedAt: Date
    ) {
        self.assetLocalIdentifier = assetLocalIdentifier
        self.creationDate = creationDate
        self.latitude = latitude
        self.longitude = longitude
        self.mediaType = mediaType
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

/// Current metadata of a photo as PhotoKit reports it now.
struct PhotoAssetSnapshot {
    let localIdentifier: String
    let coordinate: CLLocationCoordinate2D?
    let creationDate: Date?
}

enum PhotoIndexReconciler {
    /// Brings saved index records in line with the current photo library.
    /// Records whose asset is gone or no longer accessible, or whose location was removed, are dropped.
    /// Records whose location or creation date changed are refreshed with the current values.
    static func reconcile(
        _ records: [PhotoIndexRecord],
        with snapshots: [String: PhotoAssetSnapshot],
        now: Date = Date()
    ) -> [PhotoIndexRecord] {
        records.compactMap { record in
            guard let snapshot = snapshots[record.assetLocalIdentifier],
                  let coordinate = snapshot.coordinate else {
                return nil
            }

            let isUnchanged = coordinate.latitude == record.latitude
                && coordinate.longitude == record.longitude
                && snapshot.creationDate == record.creationDate
            if isUnchanged {
                return record
            }

            return PhotoIndexRecord(
                assetLocalIdentifier: record.assetLocalIdentifier,
                creationDate: snapshot.creationDate,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                mediaType: record.mediaType,
                lastIndexedAt: now
            )
        }
    }
}
