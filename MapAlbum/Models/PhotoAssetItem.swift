import CoreLocation
import Foundation
import Photos

struct PhotoAssetItem: Identifiable, Hashable {
    let id: String
    let asset: PHAsset?
    let coordinate: CLLocationCoordinate2D
    let creationDate: Date?
    let mockTitle: String?
    let mockHue: Double

    init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.asset = asset
        self.coordinate = asset.location?.coordinate ?? CLLocationCoordinate2D()
        self.creationDate = asset.creationDate
        self.mockTitle = nil
        self.mockHue = 0
    }

    init(
        id: String,
        coordinate: CLLocationCoordinate2D,
        creationDate: Date?,
        mockTitle: String,
        mockHue: Double
    ) {
        self.id = id
        self.asset = nil
        self.coordinate = coordinate
        self.creationDate = creationDate
        self.mockTitle = mockTitle
        self.mockHue = mockHue
    }

    static func == (lhs: PhotoAssetItem, rhs: PhotoAssetItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
