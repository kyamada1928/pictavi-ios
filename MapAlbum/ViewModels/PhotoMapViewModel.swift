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

    private let service: PhotoLibraryService
    private var visibleRegion: MKCoordinateRegion?

    init(service: PhotoLibraryService = PhotoLibraryService()) {
        self.service = service
    }

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        previewPhotos: [PhotoAssetItem],
        visibleRegion: MKCoordinateRegion?,
        errorMessage: String? = nil
    ) {
        self.service = service
        self.authorizationState = .authorized
        self.authorizationStatus = .authorized
        self.photos = previewPhotos
        self.visibleRegion = visibleRegion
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
        updateVisiblePhotos()

        if let focusedPhoto, !LocationUtils.region(region, contains: focusedPhoto.coordinate) {
            self.focusedPhoto = nil
        }
    }

    func focus(on photo: PhotoAssetItem) {
        focusedPhoto = photo

        let region = MKCoordinateRegion(
            center: photo.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
        )

        cameraPosition = .region(region)
        visibleRegion = region
        updateVisiblePhotos()

        visiblePhotos.removeAll { $0.id == photo.id }
        visiblePhotos.insert(photo, at: 0)
    }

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
        guard let visibleRegion else {
            visiblePhotos = Array(photos.prefix(50))
            return
        }

        visiblePhotos = photos.filter {
            LocationUtils.region(visibleRegion, contains: $0.coordinate)
        }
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
