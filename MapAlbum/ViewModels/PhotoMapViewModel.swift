import Foundation
import MapKit
import Photos
import SwiftUI
import UIKit

@MainActor
final class PhotoMapViewModel: ObservableObject {
    enum AuthorizationState {
        case notDetermined
        case authorized
        case denied
        case restricted
    }

    @Published private(set) var authorizationState: AuthorizationState = .notDetermined
    @Published private(set) var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published private(set) var photos: [PhotoAssetItem] = []
    @Published private(set) var visiblePhotos: [PhotoAssetItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var cameraPosition: MapCameraPosition = .automatic
    @Published private(set) var focusedPhoto: PhotoAssetItem?
    @Published private(set) var selectedPhoto: PhotoAssetItem?
    @Published private(set) var locationErrorMessage: String?
    @Published private(set) var isRequestingCurrentLocation = false

    private let service: PhotoLibraryService
    private let locationService: LocationService
    private var visibleRegion: MKCoordinateRegion?
    private var visibleMapRect: MKMapRect?
    private var visibleCenter: CLLocationCoordinate2D?

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
    }

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil,
        previewPhotos: [PhotoAssetItem],
        visibleRegion: MKCoordinateRegion?,
        errorMessage: String? = nil
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
        self.authorizationState = .authorized
        self.authorizationStatus = .authorized
        self.photos = previewPhotos
        self.visibleRegion = visibleRegion
        self.visibleCenter = visibleRegion?.center
        self.errorMessage = errorMessage

        if let visibleRegion {
            self.cameraPosition = .region(visibleRegion)
        } else if let region = LocationUtils.region(fitting: previewPhotos.map(\.coordinate)) {
            self.cameraPosition = .region(region)
            self.visibleRegion = region
        }

        updateVisiblePhotos()

        if previewPhotos.isEmpty, errorMessage == nil {
            self.errorMessage = "位置情報付きの写真が見つかりませんでした。"
        }
    }

    var annotationPhotos: [PhotoAssetItem] {
        let source = visibleRegion == nil ? photos : visiblePhotos
        if let focusedPhoto, source.contains(where: { $0.id == focusedPhoto.id }) {
            let remainingPhotos = source.filter { $0.id != focusedPhoto.id }
            return [focusedPhoto] + Array(remainingPhotos.prefix(DesignConstants.Map.maxAnnotationCount - 1))
        }

        return Array(source.prefix(DesignConstants.Map.maxAnnotationCount))
    }

    func refreshAuthorizationStatus() async {
        let status = service.currentAuthorizationStatus()
        applyAuthorizationStatus(status)

        if isPhotoAccessAllowed(status) {
            await loadPhotos()
        }
    }

    func requestPhotoAccess() async {
        let status = await service.requestAuthorization()
        applyAuthorizationStatus(status)

        if isPhotoAccessAllowed(status) {
            await loadPhotos()
        }
    }

    func loadPhotos() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        let fetchedPhotos = await service.fetchLocationPhotos()
        photos = fetchedPhotos
        updateVisiblePhotos()
        updateInitialCameraIfNeeded()

        if fetchedPhotos.isEmpty {
            errorMessage = "位置情報付きの写真が見つかりませんでした。"
        }

        isLoading = false
    }

    func updateVisibleRegion(_ region: MKCoordinateRegion) {
        visibleRegion = region
        visibleMapRect = nil
        visibleCenter = region.center
        updateVisiblePhotos()

        if let focusedPhoto, !LocationUtils.region(region, contains: focusedPhoto.coordinate) {
            self.focusedPhoto = nil
        }
    }

    func updateVisibleMapRect(_ mapRect: MKMapRect, region: MKCoordinateRegion) {
        visibleMapRect = mapRect
        visibleRegion = region
        visibleCenter = region.center
        updateVisiblePhotos()

        if let focusedPhoto, !LocationUtils.mapRect(mapRect, contains: focusedPhoto.coordinate) {
            self.focusedPhoto = nil
        }
    }

    func focus(on photo: PhotoAssetItem) {
        focusOnPhotoLocation(photo)
    }

    func focusOnPhotoLocation(_ photo: PhotoAssetItem) {
        focusedPhoto = photo
        selectedPhoto = photo

        let region = MKCoordinateRegion(
            center: photo.coordinate,
            span: MKCoordinateSpan(
                latitudeDelta: DesignConstants.Map.focusLatitudeDelta,
                longitudeDelta: DesignConstants.Map.focusLongitudeDelta
            )
        )

        cameraPosition = .region(region)
        visibleRegion = region
        visibleMapRect = LocationUtils.mapRectFromRegion(region)
        visibleCenter = region.center
        updateVisiblePhotos()

        visiblePhotos.removeAll { $0.id == photo.id }
        visiblePhotos.insert(photo, at: 0)
    }

    func focusOnCurrentLocation() async {
        guard !isRequestingCurrentLocation else { return }

        isRequestingCurrentLocation = true
        locationErrorMessage = nil

        do {
            let coordinate = try await locationService.requestCurrentLocation()
            let region = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
            )

            focusedPhoto = nil
            selectedPhoto = nil
            cameraPosition = .region(region)
            visibleRegion = region
            visibleMapRect = LocationUtils.mapRectFromRegion(region)
            visibleCenter = region.center
            updateVisiblePhotos()
        } catch {
            locationErrorMessage = error.localizedDescription
        }

        isRequestingCurrentLocation = false
    }

    func clearLocationError() {
        locationErrorMessage = nil
    }

    func openLocationSettings() {
        locationService.openAppSettings()
    }

    #if DEBUG
    func simulateLocationDeniedForPreview() {
        locationErrorMessage = LocationService.LocationError.denied.localizedDescription
    }
    #endif

    func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func applyAuthorizationStatus(_ status: PHAuthorizationStatus) {
        authorizationStatus = status

        switch status {
        case .authorized, .limited:
            authorizationState = .authorized
        case .denied:
            authorizationState = .denied
        case .restricted:
            authorizationState = .restricted
        case .notDetermined:
            authorizationState = .notDetermined
        @unknown default:
            authorizationState = .denied
        }
    }

    private func isPhotoAccessAllowed(_ status: PHAuthorizationStatus) -> Bool {
        status == .authorized || status == .limited
    }

    private func updateVisiblePhotos() {
        visiblePhotos = LocationUtils.visiblePhotos(
            from: photos,
            in: visibleMapRect,
            fallbackRegion: visibleRegion,
            center: visibleCenter,
            limit: DesignConstants.Tray.maxVisiblePhotos
        )
    }

    private func updateInitialCameraIfNeeded() {
        guard visibleRegion == nil, let region = LocationUtils.region(fitting: photos.map(\.coordinate)) else {
            return
        }

        cameraPosition = .region(region)
        visibleRegion = region
        updateVisiblePhotos()
    }
}
