import CoreLocation
import Foundation

enum MapAnnotationItem: Identifiable, Hashable {
    case photo(PhotoAssetItem)
    case cluster(PhotoCluster)

    var id: String {
        switch self {
        case let .photo(photo):
            return "photo-\(photo.id)"
        case let .cluster(cluster):
            return "cluster-\(cluster.id)"
        }
    }

    var coordinate: CLLocationCoordinate2D {
        switch self {
        case let .photo(photo):
            return photo.coordinate
        case let .cluster(cluster):
            return cluster.coordinate
        }
    }

    var representativeDate: Date? {
        switch self {
        case let .photo(photo):
            return photo.creationDate
        case let .cluster(cluster):
            return cluster.representativePhoto.creationDate
        }
    }

    var clusterCount: Int {
        switch self {
        case .photo:
            return 1
        case let .cluster(cluster):
            return cluster.count
        }
    }

    var updateSignature: String {
        switch self {
        case let .photo(photo):
            return "\(id)|\(photo.id)"
        case let .cluster(cluster):
            return "\(id)|\(cluster.count)|\(cluster.representativePhoto.id)"
        }
    }

    func contains(photoID: String?) -> Bool {
        guard let photoID else { return false }

        switch self {
        case let .photo(photo):
            return photo.id == photoID
        case let .cluster(cluster):
            return cluster.contains(photoID: photoID)
        }
    }
}
