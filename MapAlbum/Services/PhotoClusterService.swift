import CoreLocation
import Foundation
import MapKit

struct PhotoClusterService {
    func makeAnnotationItems(
        from photos: [PhotoAssetItem],
        region: MKCoordinateRegion?,
        focusedPhotoID: String?
    ) -> [MapAnnotationItem] {
        PerformanceLogger.measure("PhotoClusterService.makeAnnotationItems candidates=\(photos.count)") {
            guard let region, !photos.isEmpty else {
                return limitedItems(
                    photos.map { .photo($0) },
                    focusedPhotoID: focusedPhotoID
                )
            }

            let gridSize = gridSize(for: region)
            var groupedPhotos: [GridKey: [PhotoAssetItem]] = [:]
            groupedPhotos.reserveCapacity(photos.count)

            for photo in photos {
                groupedPhotos[gridKey(for: photo.coordinate, gridSize: gridSize), default: []].append(photo)
            }

            let items = groupedPhotos.map { key, photos in
                if photos.count >= DesignConstants.Map.Cluster.minimumClusterCount {
                    return MapAnnotationItem.cluster(
                        PhotoCluster(id: key.id, photos: photos)
                    )
                } else {
                    return MapAnnotationItem.photo(photos[0])
                }
            }

            let limited = limitedItems(items, focusedPhotoID: focusedPhotoID)
            PerformanceLogger.log(
                "cluster items=\(limited.count) clusters=\(limited.filter(\.isCluster).count) grid=\(String(format: "%.4f", gridSize.latitude))"
            )
            return limited
        }
    }

    private func limitedItems(
        _ items: [MapAnnotationItem],
        focusedPhotoID: String?
    ) -> [MapAnnotationItem] {
        let sortedItems = items.sorted { lhs, rhs in
            let lhsFocused = lhs.contains(photoID: focusedPhotoID)
            let rhsFocused = rhs.contains(photoID: focusedPhotoID)

            if lhsFocused != rhsFocused {
                return lhsFocused
            }

            if lhs.clusterCount != rhs.clusterCount {
                return lhs.clusterCount > rhs.clusterCount
            }

            switch (lhs.representativeDate, rhs.representativeDate) {
            case let (lhsDate?, rhsDate?):
                return lhsDate > rhsDate
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                return lhs.id < rhs.id
            }
        }

        return Array(sortedItems.prefix(DesignConstants.Map.Cluster.maxAnnotationItems))
    }

    private func gridSize(for region: MKCoordinateRegion) -> GridSize {
        let latitudeDelta = region.span.latitudeDelta
        let latitudeSize: CLLocationDegrees

        switch latitudeDelta {
        case 60...:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleContinent
        case 20..<60:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleCountry
        case 5..<20:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleRegion
        case 1..<5:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleCity
        case 0.2..<1:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleArea
        default:
            latitudeSize = DesignConstants.Map.Cluster.gridScaleStreet
        }

        let longitudeScale = max(cos(region.center.latitude * .pi / 180), 0.25)
        return GridSize(latitude: latitudeSize, longitude: latitudeSize / longitudeScale)
    }

    private func gridKey(for coordinate: CLLocationCoordinate2D, gridSize: GridSize) -> GridKey {
        let latitudeIndex = Int(floor((coordinate.latitude + 90) / gridSize.latitude))
        let longitudeIndex = Int(floor((normalizedLongitude(coordinate.longitude) + 180) / gridSize.longitude))
        return GridKey(latitudeIndex: latitudeIndex, longitudeIndex: longitudeIndex)
    }

    private func normalizedLongitude(_ longitude: CLLocationDegrees) -> CLLocationDegrees {
        var value = longitude
        while value < -180 { value += 360 }
        while value > 180 { value -= 360 }
        return value
    }
}

private struct GridSize {
    let latitude: CLLocationDegrees
    let longitude: CLLocationDegrees
}

private struct GridKey: Hashable {
    let latitudeIndex: Int
    let longitudeIndex: Int

    var id: String {
        "\(latitudeIndex)-\(longitudeIndex)"
    }
}

private extension MapAnnotationItem {
    var isCluster: Bool {
        if case .cluster = self {
            return true
        }

        return false
    }
}
