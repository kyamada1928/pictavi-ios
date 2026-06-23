import Foundation
import MapKit
import Photos
import PhotosUI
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
    @Published private(set) var loadMode: PhotoLoadMode
    @Published private(set) var scanProgress: PhotoScanProgress = .empty
    @Published private(set) var isFullScanInProgress = false
    @Published private(set) var didLoadFromIndexCache = false

    private let service: PhotoLibraryService
    private let locationService: LocationService
    private let clusterService: PhotoClusterService
    private let indexStore: PhotoIndexStore
    private var settingsStore: PhotoLoadSettingsStore
    private var visibleRegion: MKCoordinateRegion?
    private var visibleMapRect: MKMapRect?
    private var visibleCenter: CLLocationCoordinate2D?
    private var lastVisiblePhotoIDs: [String] = []
    private var lastAnnotationItemIDs: [String] = []
    private var lastCameraUpdateRegion: MKCoordinateRegion?
    private var fullScanTask: Task<Void, Never>?

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService(),
        indexStore: PhotoIndexStore = PhotoIndexStore(),
        settingsStore: PhotoLoadSettingsStore = PhotoLoadSettingsStore()
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
        self.clusterService = clusterService
        self.indexStore = indexStore
        self.settingsStore = settingsStore
        self.loadMode = settingsStore.loadMode
    }

    init(
        service: PhotoLibraryService = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService(),
        indexStore: PhotoIndexStore = PhotoIndexStore(),
        settingsStore: PhotoLoadSettingsStore = PhotoLoadSettingsStore(),
        previewPhotos: [PhotoAssetItem],
        visibleRegion: MKCoordinateRegion?,
        errorMessage: String? = nil,
        isPhotoFetchLimited: Bool = false,
        loadMode: PhotoLoadMode = .quick1000,
        scanProgress: PhotoScanProgress = .empty,
        isFullScanInProgress: Bool = false
    ) {
        self.service = service
        self.locationService = locationService ?? LocationService()
        self.clusterService = clusterService
        self.indexStore = indexStore
        self.settingsStore = settingsStore
        self.loadMode = loadMode
        self.authorizationState = .authorized
        self.authorizationStatus = .authorized
        self.photos = previewPhotos
        self.visibleRegion = visibleRegion
        self.visibleCenter = visibleRegion?.center
        self.errorMessage = errorMessage
        self.isPhotoFetchLimited = isPhotoFetchLimited
        self.scanProgress = scanProgress
        self.isFullScanInProgress = isFullScanInProgress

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

        switch loadMode {
        case .quick1000:
            await loadQuickPhotos()
        case .fullScan:
            let cachedPhotos = await PerformanceLogger.measure("PhotoIndexStore.loadPhotoItems") {
                await indexStore.loadPhotoItems()
            }

            if cachedPhotos.isEmpty {
                PerformanceLogger.log("full scan cache is empty; falling back to quick mode display")
                settingsStore.loadMode = .quick1000
                loadMode = .quick1000
                await loadQuickPhotos()
            } else {
                applyLoadedPhotos(cachedPhotos, isLimited: false, loadedFromIndexCache: true)
            }
        }

        isLoading = false
    }

    func setLoadMode(_ mode: PhotoLoadMode) {
        guard mode != loadMode || mode == .fullScan else { return }

        switch mode {
        case .quick1000:
            cancelFullScan()
            settingsStore.loadMode = .quick1000
            loadMode = .quick1000
            Task {
                await loadPhotos()
            }
        case .fullScan:
            startFullScan()
        }
    }

    func startFullScan() {
        guard !isFullScanInProgress else { return }

        fullScanTask?.cancel()
        settingsStore.loadMode = .fullScan
        loadMode = .fullScan
        scanProgress = .empty
        isFullScanInProgress = true
        errorMessage = nil

        fullScanTask = Task { [service, indexStore] in
            do {
                let records = try await service.scanLocationPhotoIndex { progress in
                    Task { @MainActor in
                        self.scanProgress = progress
                    }
                }

                try await indexStore.save(records: records)
                let indexedPhotos = await indexStore.loadPhotoItems()

                await MainActor.run {
                    self.applyLoadedPhotos(indexedPhotos, isLimited: false, loadedFromIndexCache: true)
                    self.scanProgress = PhotoScanProgress(
                        scannedCount: self.scanProgress.totalCount,
                        totalCount: self.scanProgress.totalCount,
                        locatedPhotoCount: indexedPhotos.count
                    )
                    self.isFullScanInProgress = false
                    self.fullScanTask = nil
                }
            } catch is CancellationError {
                await MainActor.run {
                    self.isFullScanInProgress = false
                    self.fullScanTask = nil
                    self.scanProgress = .empty
                    self.settingsStore.loadMode = .quick1000
                    self.loadMode = .quick1000
                }
            } catch {
                await MainActor.run {
                    self.isFullScanInProgress = false
                    self.fullScanTask = nil
                    self.errorMessage = "全件スキャンに失敗しました。時間をおいて再度お試しください。"
                }
            }
        }
    }

    func cancelFullScan() {
        fullScanTask?.cancel()
        fullScanTask = nil
        isFullScanInProgress = false
        scanProgress = .empty
        settingsStore.loadMode = .quick1000
        loadMode = .quick1000
    }

    func openLimitedPhotoPicker() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = scene.windows.first(where: \.isKeyWindow)?.rootViewController else {
            return
        }

        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: rootViewController)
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

    private func loadQuickPhotos() async {
        let fetchedPhotos = await PerformanceLogger.measure("PhotoLibraryService.fetchLocationPhotos") {
            await service.fetchLocationPhotos(limit: DesignConstants.Performance.photoFetchLimit)
        }
        let isLimited = fetchedPhotos.count >= DesignConstants.Performance.photoFetchLimit
        applyLoadedPhotos(fetchedPhotos, isLimited: isLimited, loadedFromIndexCache: false)

        if isLimited {
            PerformanceLogger.log("photo fetch reached limit=\(DesignConstants.Performance.photoFetchLimit); additional location photos may exist")
        }
    }

    private func applyLoadedPhotos(
        _ loadedPhotos: [PhotoAssetItem],
        isLimited: Bool,
        loadedFromIndexCache: Bool
    ) {
        photos = loadedPhotos
        isPhotoFetchLimited = isLimited
        didLoadFromIndexCache = loadedFromIndexCache
        updateVisiblePhotos()
        updateInitialCameraIfNeeded()

        if loadedPhotos.isEmpty {
            errorMessage = "位置情報付きの写真が見つかりませんでした。"
        }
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
