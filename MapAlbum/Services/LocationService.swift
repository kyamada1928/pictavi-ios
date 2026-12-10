import CoreLocation
import Foundation
import UIKit

@MainActor
final class LocationService: NSObject, ObservableObject {
    enum LocationError: LocalizedError {
        case denied
        case restricted
        case unavailable

        var errorDescription: String? {
            switch self {
            case .denied:
                return String(localized: "現在地の使用が許可されていません。設定アプリで位置情報の使用を許可してください。")
            case .restricted:
                return String(localized: "この端末では現在地を使用できません。")
            case .unavailable:
                return String(localized: "現在地を取得できませんでした。時間をおいてもう一度お試しください。")
            }
        }
    }

    private let manager = CLLocationManager()
    /// Callers waiting for the current location; one `requestLocation()` serves them all
    /// (e.g. the launch request and the current location button).
    private var continuations: [CheckedContinuation<CLLocationCoordinate2D, Error>] = []

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    var isAuthorized: Bool {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return true
        default:
            return false
        }
    }

    func requestCurrentLocation() async throws -> CLLocationCoordinate2D {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            return try await withCheckedThrowingContinuation { continuation in
                let isAlreadyLocating = !continuations.isEmpty
                continuations.append(continuation)
                if !isAlreadyLocating {
                    manager.requestLocation()
                }
            }
        case .denied:
            throw LocationError.denied
        case .restricted:
            throw LocationError.restricted
        @unknown default:
            throw LocationError.unavailable
        }

        return try await withCheckedThrowingContinuation { continuation in
            continuations.append(continuation)
        }
    }

    func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func finish(with result: Result<CLLocationCoordinate2D, Error>) {
        let waiting = continuations
        continuations = []

        for continuation in waiting {
            switch result {
            case let .success(coordinate):
                continuation.resume(returning: coordinate)
            case let .failure(error):
                continuation.resume(throwing: error)
            }
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .denied:
                finish(with: .failure(LocationError.denied))
            case .restricted:
                finish(with: .failure(LocationError.restricted))
            case .authorizedWhenInUse, .authorizedAlways:
                // The delegate also reports the initial status at launch.
                // Only locate when a caller is waiting (the current location button or the launch request).
                guard !continuations.isEmpty else { return }
                manager.requestLocation()
            case .notDetermined:
                break
            @unknown default:
                finish(with: .failure(LocationError.unavailable))
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard let location = locations.last else {
                finish(with: .failure(LocationError.unavailable))
                return
            }

            finish(with: .success(location.coordinate))
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            finish(with: .failure(error))
        }
    }
}
