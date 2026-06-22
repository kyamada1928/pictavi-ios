import CoreLocation
import MapKit

enum LocationUtils {
    private static let worldMapRect = MKMapRect.world

    static func region(_ region: MKCoordinateRegion, contains coordinate: CLLocationCoordinate2D) -> Bool {
        let latitudeMin = region.center.latitude - region.span.latitudeDelta / 2
        let latitudeMax = region.center.latitude + region.span.latitudeDelta / 2

        guard coordinate.latitude >= latitudeMin, coordinate.latitude <= latitudeMax else {
            return false
        }

        let longitudeMin = normalizedLongitude(region.center.longitude - region.span.longitudeDelta / 2)
        let longitudeMax = normalizedLongitude(region.center.longitude + region.span.longitudeDelta / 2)
        let longitude = normalizedLongitude(coordinate.longitude)

        if longitudeMin <= longitudeMax {
            return longitude >= longitudeMin && longitude <= longitudeMax
        } else {
            return longitude >= longitudeMin || longitude <= longitudeMax
        }
    }

    static func mapRectFromRegion(_ region: MKCoordinateRegion) -> MKMapRect {
        let topLeft = CLLocationCoordinate2D(
            latitude: region.center.latitude + region.span.latitudeDelta / 2,
            longitude: region.center.longitude - region.span.longitudeDelta / 2
        )
        let bottomRight = CLLocationCoordinate2D(
            latitude: region.center.latitude - region.span.latitudeDelta / 2,
            longitude: region.center.longitude + region.span.longitudeDelta / 2
        )

        let topLeftPoint = MKMapPoint(topLeft)
        let bottomRightPoint = MKMapPoint(bottomRight)
        let origin = MKMapPoint(x: min(topLeftPoint.x, bottomRightPoint.x), y: min(topLeftPoint.y, bottomRightPoint.y))
        let size = MKMapSize(width: abs(topLeftPoint.x - bottomRightPoint.x), height: abs(topLeftPoint.y - bottomRightPoint.y))

        return MKMapRect(origin: origin, size: size)
    }

    static func mapRect(_ mapRect: MKMapRect, contains coordinate: CLLocationCoordinate2D) -> Bool {
        guard !mapRect.isNull, !mapRect.isEmpty else { return false }

        if mapRect.width >= worldMapRect.width {
            return latitudeRange(of: mapRect).contains(coordinate.latitude)
        }

        let point = MKMapPoint(coordinate)
        if mapRect.contains(point) {
            return true
        }

        let shiftedLeft = MKMapPoint(x: point.x - worldMapRect.width, y: point.y)
        if mapRect.contains(shiftedLeft) {
            return true
        }

        let shiftedRight = MKMapPoint(x: point.x + worldMapRect.width, y: point.y)
        return mapRect.contains(shiftedRight)
    }

    static func visiblePhotos(
        from photos: [PhotoAssetItem],
        in mapRect: MKMapRect?,
        fallbackRegion: MKCoordinateRegion?,
        center: CLLocationCoordinate2D?,
        limit: Int
    ) -> [PhotoAssetItem] {
        let filteredPhotos: [PhotoAssetItem]

        if let mapRect {
            filteredPhotos = photos.filter { Self.mapRect(mapRect, contains: $0.coordinate) }
        } else if let fallbackRegion {
            filteredPhotos = photos.filter { region(fallbackRegion, contains: $0.coordinate) }
        } else {
            filteredPhotos = photos
        }

        return sortedByDistanceThenDate(filteredPhotos, from: center).prefixArray(limit)
    }

    static func sortedByDistanceThenDate(
        _ photos: [PhotoAssetItem],
        from center: CLLocationCoordinate2D?
    ) -> [PhotoAssetItem] {
        guard let center else {
            return photos.sorted { newerFirst($0.creationDate, $1.creationDate) }
        }

        let centerLocation = CLLocation(latitude: center.latitude, longitude: center.longitude)

        return photos.sorted { lhs, rhs in
            let lhsDistance = centerLocation.distance(from: CLLocation(latitude: lhs.coordinate.latitude, longitude: lhs.coordinate.longitude))
            let rhsDistance = centerLocation.distance(from: CLLocation(latitude: rhs.coordinate.latitude, longitude: rhs.coordinate.longitude))

            if abs(lhsDistance - rhsDistance) > 0.5 {
                return lhsDistance < rhsDistance
            }

            return newerFirst(lhs.creationDate, rhs.creationDate)
        }
    }

    static func region(fitting coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion? {
        guard !coordinates.isEmpty else { return nil }

        let latitudes = coordinates.map(\.latitude)
        let longitudes = coordinates.map(\.longitude)

        guard
            let minLatitude = latitudes.min(),
            let maxLatitude = latitudes.max(),
            let minLongitude = longitudes.min(),
            let maxLongitude = longitudes.max()
        else {
            return nil
        }

        let center = CLLocationCoordinate2D(
            latitude: (minLatitude + maxLatitude) / 2,
            longitude: (minLongitude + maxLongitude) / 2
        )
        let latitudeDelta = max((maxLatitude - minLatitude) * 1.4, 0.02)
        let longitudeDelta = max((maxLongitude - minLongitude) * 1.4, 0.02)

        return MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(latitudeDelta: min(latitudeDelta, 140), longitudeDelta: min(longitudeDelta, 360))
        )
    }

    private static func latitudeRange(of mapRect: MKMapRect) -> ClosedRange<CLLocationDegrees> {
        let topLatitude = MKMapPoint(x: mapRect.midX, y: mapRect.minY).coordinate.latitude
        let bottomLatitude = MKMapPoint(x: mapRect.midX, y: mapRect.maxY).coordinate.latitude
        return min(topLatitude, bottomLatitude)...max(topLatitude, bottomLatitude)
    }

    private static func newerFirst(_ lhs: Date?, _ rhs: Date?) -> Bool {
        switch (lhs, rhs) {
        case let (lhs?, rhs?):
            return lhs > rhs
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            return false
        }
    }

    private static func normalizedLongitude(_ longitude: CLLocationDegrees) -> CLLocationDegrees {
        var value = longitude
        while value < -180 { value += 360 }
        while value > 180 { value -= 360 }
        return value
    }
}

private extension Array {
    func prefixArray(_ maxLength: Int) -> [Element] {
        Array(prefix(maxLength))
    }
}
