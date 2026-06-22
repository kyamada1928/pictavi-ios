import CoreLocation
import MapKit

enum LocationUtils {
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

    private static func normalizedLongitude(_ longitude: CLLocationDegrees) -> CLLocationDegrees {
        var value = longitude
        while value < -180 { value += 360 }
        while value > 180 { value -= 360 }
        return value
    }
}
