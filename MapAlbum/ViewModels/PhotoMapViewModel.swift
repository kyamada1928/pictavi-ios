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
    @Published private(set) var annotationItems: [MapAnnotationItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var cameraPosition: MapCameraPosition = .automatic
    @Published private(set) var focusedPhoto: PhotoAssetItem?
    @Published private(set) var selectedPhoto: PhotoAssetItem?
    @Published private(set) var locationErrorMessage: String?
    @Published private(set) var isRequestingCurrentLocation = false
    @Published private(set) var isPhotoFetchLimited = false

    private let service: PhotoLibraryService
    private let locationService: LocationService
    private let clusterService: PhotoClusterService
    private var visibleRegion: MKCoordinateRegion?
    private var visibleMapRect: MKMapRect?
    private var visibleCenter: CLLocationCoordinate2D?
    private var lastVisiblePhotoIDs: [String] = []
    private var lastAnnotationItemIDs: [String] = []
    private var lastCameraUpdateRegion: MKCoordinateRegion?

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService()
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
        self.clusterService = clusterService
    }

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService(),
        previewPhotos: [PhotoAssetItem],
        visibleRegion: MKCoordinateRegion?,
        errorMessage: String? = nil,
        isPhotoFetchLimited: Bool = false
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
        self.clusterService = clusterService
        self.authorizationState = .authorized
        self.authorizationStatus = .authorized
        self.photos = previewPhotos
        self.visibleRegion = visibleRegion
        self.visibleCenter = visibleRegion?.center
        self.errorMessage = errorMessage
        self.isPhotoFetchLimited = isPhotoFetchLimited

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

        let fetchedPhotos = await PerformanceLogger.measure("PhotoLibraryService.fetchLocationPhotos") {
            await service.fetchLocationPhotos(limit: DesignConstants.Performance.photoFetchLimit)
        }
        photos = fetchedPhotos
        isPhotoFetchLimited = fetchedPhotos.count >= DesignConstants.Performance.photoFetchLimit
        updateVisiblePhotos()
        updateInitialCameraIfNeeded()

        if fetchedPhotos.isEmpty {
            errorMessage = "位置情報付きの写真が見つかりませんでした。"
        }

        if isPhotoFetchLimited {
            PerformanceLogger.log("photo fetch reached limit=\(DesignConstants.Performance.photoFetchLimit); additional location photos may exist")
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
        guard shouldApplyCameraUpdate(region) else { return }

        visibleMapRect = mapRect
        visibleRegion = region
        visibleCenter = region.center
        lastCameraUpdateRegion = region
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
        lastCameraUpdateRegion = region
        updateVisiblePhotos()

        visiblePhotos.removeAll { $0.id == photo.id }
        visiblePhotos.insert(photo, at: 0)
    }

    func focusOnCluster(_ cluster: PhotoCluster) {
        focusedPhoto = nil
        selectedPhoto = nil

        let region = paddedFocusRegion(for: cluster.boundingRegion)
        cameraPosition = .region(region)
        visibleRegion = region
        visibleMapRect = LocationUtils.mapRectFromRegion(region)
        visibleCenter = region.center
        lastCameraUpdateRegion = region
        updateVisiblePhotos()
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
            lastCameraUpdateRegion = region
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

    func simulateCurrentLocationLoadingForPreview() {
        isRequestingCurrentLocation = true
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
        let annotationCandidatePhotos = PerformanceLogger.measure("annotation candidates update photos=\(photos.count)") {
            LocationUtils.visiblePhotos(
                from: photos,
                in: visibleMapRect,
                fallbackRegion: visibleRegion,
                center: visibleCenter,
                limit: DesignConstants.Map.Cluster.maxInputPhotos
            )
        }
        let updatedVisiblePhotos = Array(annotationCandidatePhotos.prefix(DesignConstants.Tray.maxVisiblePhotos))
        let visibleIDs = updatedVisiblePhotos.map(\.id)

        if visibleIDs != lastVisiblePhotoIDs {
            visiblePhotos = updatedVisiblePhotos
            lastVisiblePhotoIDs = visibleIDs
            PerformanceLogger.log("visiblePhotos count=\(updatedVisiblePhotos.count)")
        }

        updateAnnotationItems(candidatePhotos: annotationCandidatePhotos)
    }

    private func updateInitialCameraIfNeeded() {
        guard visibleRegion == nil, let region = LocationUtils.region(fitting: photos.map(\.coordinate)) else {
            return
        }

        cameraPosition = .region(region)
        visibleRegion = region
        visibleCenter = region.center
        lastCameraUpdateRegion = region
        updateVisiblePhotos()
    }

    private func updateAnnotationItems(candidatePhotos: [PhotoAssetItem]) {
        let updatedAnnotationItems = clusterService.makeAnnotationItems(
            from: candidatePhotos,
            region: visibleRegion,
            focusedPhotoID: focusedPhoto?.id
        )

        let annotationIDs = updatedAnnotationItems.map(\.updateSignature)
        guard annotationIDs != lastAnnotationItemIDs else { return }

        annotationItems = updatedAnnotationItems
        lastAnnotationItemIDs = annotationIDs
        PerformanceLogger.log("annotationItems count=\(updatedAnnotationItems.count)")
    }

    private func paddedFocusRegion(for region: MKCoordinateRegion) -> MKCoordinateRegion {
        MKCoordinateRegion(
            center: region.center,
            span: MKCoordinateSpan(
                latitudeDelta: max(
                    region.span.latitudeDelta,
                    DesignConstants.Map.Cluster.minZoomLatitudeDelta
                ),
                longitudeDelta: max(
                    region.span.longitudeDelta,
                    DesignConstants.Map.Cluster.minZoomLongitudeDelta
                )
            )
        )
    }

    private func shouldApplyCameraUpdate(_ region: MKCoordinateRegion) -> Bool {
        guard let lastCameraUpdateRegion else { return true }

        let centerDelta = abs(region.center.latitude - lastCameraUpdateRegion.center.latitude)
            + abs(region.center.longitude - lastCameraUpdateRegion.center.longitude)
        let latitudeSpanDeltaRatio = abs(region.span.latitudeDelta - lastCameraUpdateRegion.span.latitudeDelta)
            / max(lastCameraUpdateRegion.span.latitudeDelta, 0.000001)
        let longitudeSpanDeltaRatio = abs(region.span.longitudeDelta - lastCameraUpdateRegion.span.longitudeDelta)
            / max(lastCameraUpdateRegion.span.longitudeDelta, 0.000001)

        return centerDelta > DesignConstants.Performance.mapUpdateCenterTolerance
            || latitudeSpanDeltaRatio > DesignConstants.Performance.mapUpdateSpanToleranceRatio
            || longitudeSpanDeltaRatio > DesignConstants.Performance.mapUpdateSpanToleranceRatio
    }
}
