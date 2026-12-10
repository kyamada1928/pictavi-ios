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
    /// All photos in the visible map area; `visiblePhotos` holds only the first few for the tray.
    @Published private(set) var visiblePhotoCount = 0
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
    /// The scan finished and its results are on the map; the scan screen stays up with a summary until closed,
    /// so the banner requested at scan start can still appear without the scan itself waiting for it.
    @Published private(set) var isShowingFullScanResult = false
    @Published private(set) var didLoadFromIndexCache = false

    private let service: PhotoLibraryProviding
    private let locationService: LocationService
    private let clusterService: PhotoClusterService
    private let indexStore: PhotoIndexStoring
    private var settingsStore: PhotoLoadSettingsStore
    private var visibleRegion: MKCoordinateRegion?
    private var visibleMapRect: MKMapRect?
    private var visibleCenter: CLLocationCoordinate2D?
    private var lastVisiblePhotoIDs: [String] = []
    private var lastAnnotationItemIDs: [String] = []
    private var lastCameraUpdateRegion: MKCoordinateRegion?
    private var fullScanTask: Task<Void, Never>?
    /// Incremented whenever the displayed photo set is about to be replaced or invalidated
    /// (load, full scan start/cancel, photo access change). Async work captures the value
    /// and only applies its results while it is still current.
    private var contentGeneration = 0
    private var hasAppliedInitialAuthorization = false
    private var hasEnteredBackground = false
    private var hasPositionedInitialCamera = false
    /// The launch move to the current location is tried once per process, when the map first appears.
    private var hasStartedLaunchLocation = false
    /// Set when the user moves the map (or the app leaves the foreground) before the launch location arrives.
    private var isLaunchLocationSuperseded = false

    init(
        service: PhotoLibraryProviding = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService(),
        indexStore: PhotoIndexStoring = PhotoIndexStore(),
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
        service: PhotoLibraryProviding = PhotoLibraryService(),
        locationService: LocationService? = nil,
        clusterService: PhotoClusterService = PhotoClusterService(),
        indexStore: PhotoIndexStoring = PhotoIndexStore(),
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
            self.errorMessage = String(localized: "位置情報付きの写真が見つかりませんでした。")
        }
    }

    func refreshAuthorizationStatus() async {
        let status = service.currentAuthorizationStatus()
        hasAppliedInitialAuthorization = true
        applyAuthorizationStatus(status)

        guard isPhotoAccessAllowed(status) else {
            // Remove anything left from an earlier grant (e.g. access revoked while the app was not running).
            clearPhotoData()
            return
        }

        if status == .limited, loadMode == .quick1000 {
            // Full scan mode reconciles the index while loading; quick mode does not read it.
            await pruneIndexToAccessiblePhotos()
        }
        await loadPhotos()
    }

    func requestPhotoAccess() async {
        let status = await service.requestAuthorization()
        applyAuthorizationStatus(status)

        if isPhotoAccessAllowed(status) {
            await loadPhotos()
        }
    }

    /// Photo access can only change in the Settings app, which sends PicTrail to the background.
    /// Plain inactive -> active transitions (Notification Center, Control Center, system alerts) are ignored.
    func handleScenePhaseChange(_ phase: ScenePhase) async {
        switch phase {
        case .background:
            hasEnteredBackground = true
            // Returning to the app must not jump to the current location.
            isLaunchLocationSuperseded = true
        case .active:
            guard hasEnteredBackground else { return }
            hasEnteredBackground = false
            await handleAppDidBecomeActive()
        default:
            break
        }
    }

    /// Re-checks photo access when the app returns to the foreground.
    /// The user may have changed access or the Limited selection in the Settings app.
    func handleAppDidBecomeActive() async {
        guard hasAppliedInitialAuthorization else { return }

        let previousStatus = authorizationStatus
        let status = service.currentAuthorizationStatus()
        applyAuthorizationStatus(status)

        guard isPhotoAccessAllowed(status) else {
            clearPhotoData()
            return
        }

        if status != previousStatus {
            await reloadAfterPhotoAccessChange()
        } else if status == .limited, !isFullScanInProgress {
            // Limited selections can change without a status change. A running scan is left alone:
            // it resolves its records against the current selection before saving.
            await reloadAfterPhotoAccessChange()
        }
    }

    /// Reloads photos after the accessible set may have changed (Limited picker, Settings app).
    func reloadAfterPhotoAccessChange() async {
        guard isPhotoAccessAllowed(authorizationStatus) else { return }

        if isFullScanInProgress {
            // The running scan was started under the previous access scope; never save its results.
            stopFullScan()
        }
        if loadMode == .quick1000 {
            await pruneIndexToAccessiblePhotos()
        }
        await loadPhotos()
    }

    func loadPhotos() async {
        // A running scan delivers fresh results itself; loading now would invalidate it.
        guard !isFullScanInProgress else { return }

        let generation = beginContentUpdate()
        isLoading = true
        errorMessage = nil

        switch loadMode {
        case .quick1000:
            let fetchedPhotos = await fetchQuickPhotos()
            guard isCurrent(generation) else { return }
            applyQuickPhotos(fetchedPhotos)
        case .fullScan:
            let writeToken = indexStore.makeWriteToken()
            let records = await PerformanceLogger.measure("PhotoIndexStore.loadRecords") {
                await indexStore.loadRecords()
            }
            let resolved = await PerformanceLogger.measure("PhotoLibraryService.resolveIndexRecords") {
                await service.resolveIndexRecords(records)
            }
            guard isCurrent(generation) else { return }

            if resolved.records != records {
                // Drop deleted, no-longer-accessible and GPS-removed photos; refresh changed GPS/dates.
                _ = try? await indexStore.save(records: resolved.records, token: writeToken)
                guard isCurrent(generation) else { return }
            }

            if resolved.items.isEmpty {
                PerformanceLogger.log("full scan cache is empty; falling back to quick mode display")
                settingsStore.loadMode = .quick1000
                loadMode = .quick1000
                let fetchedPhotos = await fetchQuickPhotos()
                guard isCurrent(generation) else { return }
                applyQuickPhotos(fetchedPhotos)
            } else {
                applyLoadedPhotos(resolved.items, isLimited: false, loadedFromIndexCache: true)
            }
        }

        isLoading = false
    }

    func setLoadMode(_ mode: PhotoLoadMode) {
        guard mode != loadMode || mode == .fullScan else { return }

        switch mode {
        case .quick1000:
            stopFullScan()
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
        // Writes prepared before this scan (e.g. index pruning) must not overwrite its result.
        indexStore.invalidatePendingWrites()
        let generation = beginContentUpdate()
        let writeToken = indexStore.makeWriteToken()
        settingsStore.loadMode = .fullScan
        loadMode = .fullScan
        scanProgress = .empty
        isShowingFullScanResult = false
        isFullScanInProgress = true
        errorMessage = nil

        fullScanTask = Task { [service, indexStore] in
            do {
                let records = try await service.scanLocationPhotoIndex { progress in
                    Task { @MainActor in
                        self.applyScanProgress(progress, generation: generation)
                    }
                }
                try ensureCurrent(generation)

                let resolved = await service.resolveIndexRecords(records)
                try ensureCurrent(generation)

                guard try await indexStore.save(records: resolved.records, token: writeToken) else {
                    // Cancelled, restarted or access revoked while preparing the write.
                    throw CancellationError()
                }
                try ensureCurrent(generation)

                applyLoadedPhotos(resolved.items, isLimited: false, loadedFromIndexCache: true)
                scanProgress = PhotoScanProgress(
                    scannedCount: scanProgress.totalCount,
                    totalCount: scanProgress.totalCount,
                    locatedPhotoCount: resolved.items.count
                )
                isFullScanInProgress = false
                isShowingFullScanResult = true
                fullScanTask = nil
            } catch is CancellationError {
                // A newer action (cancel, restart, access change) already owns the state.
                guard isCurrent(generation) else { return }
                cancelFullScan()
            } catch {
                guard isCurrent(generation) else { return }
                isFullScanInProgress = false
                fullScanTask = nil
                errorMessage = String(localized: "全件スキャンに失敗しました。時間をおいて再度お試しください。")
            }
        }
    }

    /// Closes the completed scan screen. The results were already applied when the scan finished.
    func dismissFullScanResult() {
        isShowingFullScanResult = false
    }

    /// Cancels a running full scan and returns to quick mode.
    /// Nothing from the cancelled scan is saved or shown afterwards.
    func cancelFullScan() {
        stopFullScan()
        // The scan start invalidated any load in flight, and the screen may still show
        // full-index results, so reload what quick mode should display.
        let generation = contentGeneration
        Task {
            // Skip if the user already started another scan or something else replaced the content.
            guard isCurrent(generation) else { return }
            await loadPhotos()
        }
    }

    func openLimitedPhotoPicker() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = scene.windows.first(where: \.isKeyWindow)?.rootViewController else {
            return
        }

        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: rootViewController) { [weak self] _ in
            Task { @MainActor in
                await self?.reloadAfterPhotoAccessChange()
            }
        }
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
        isLaunchLocationSuperseded = true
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
        isLaunchLocationSuperseded = true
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
        isLaunchLocationSuperseded = true
        locationErrorMessage = nil

        do {
            let coordinate = try await locationService.requestCurrentLocation()
            moveCamera(toCurrentLocation: coordinate)
        } catch {
            locationErrorMessage = error.localizedDescription
        }

        isRequestingCurrentLocation = false
    }

    /// Moves the map near the current location the first time the map appears, if location access
    /// was already granted. Never asks for permission, never blocks the map, and silently keeps the
    /// initial display (photos or the default map) when the location is unavailable.
    func moveToCurrentLocationOnLaunchIfAuthorized() async {
        guard !hasStartedLaunchLocation else { return }
        hasStartedLaunchLocation = true
        guard locationService.isAuthorized else { return }

        #if DEBUG
        // Debug builds only: `-PicTaviLaunchLocationDelay <seconds>` delays the result so that
        // moving the map before the location arrives can be tested.
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-PicTaviLaunchLocationDelay"), index + 1 < arguments.count,
           let seconds = Double(arguments[index + 1]) {
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        }
        #endif

        guard let coordinate = try? await locationService.requestCurrentLocation() else { return }
        // The map writes `positionedByUser` back through the binding when the user pans or zooms.
        guard !isLaunchLocationSuperseded, !cameraPosition.positionedByUser else {
            PerformanceLogger.log("launch location skipped; the map was already moved")
            return
        }

        PerformanceLogger.log("launch location applied")
        moveCamera(toCurrentLocation: coordinate)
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

    private func fetchQuickPhotos() async -> [PhotoAssetItem] {
        await PerformanceLogger.measure("PhotoLibraryService.fetchLocationPhotos") {
            await service.fetchLocationPhotos(limit: DesignConstants.Performance.photoFetchLimit)
        }
    }

    private func applyQuickPhotos(_ fetchedPhotos: [PhotoAssetItem]) {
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

        let loadedIDs = Set(loadedPhotos.map(\.id))
        if let focusedPhoto, !loadedIDs.contains(focusedPhoto.id) {
            self.focusedPhoto = nil
        }
        if let selectedPhoto, !loadedIDs.contains(selectedPhoto.id) {
            self.selectedPhoto = nil
        }

        // Photo equality is ID based; force a refresh so changed coordinates and dates are shown.
        lastVisiblePhotoIDs = []
        lastAnnotationItemIDs = []
        updateVisiblePhotos()
        updateInitialCameraIfNeeded()

        if loadedPhotos.isEmpty {
            errorMessage = String(localized: "位置情報付きの写真が見つかりませんでした。")
        }
    }

    /// Removes all photo information from memory and disk after photo access was lost.
    private func clearPhotoData() {
        // Touch PhotoKit only if photos were shown; before authorization it could trigger the system prompt.
        let hadPhotoData = !photos.isEmpty || didLoadFromIndexCache
        fullScanTask?.cancel()
        fullScanTask = nil
        beginContentUpdate()
        indexStore.deleteIndex()

        isFullScanInProgress = false
        isShowingFullScanResult = false
        scanProgress = .empty
        settingsStore.loadMode = .quick1000
        loadMode = .quick1000
        photos = []
        visiblePhotos = []
        visiblePhotoCount = 0
        annotationItems = []
        lastVisiblePhotoIDs = []
        lastAnnotationItemIDs = []
        focusedPhoto = nil
        selectedPhoto = nil
        isPhotoFetchLimited = false
        didLoadFromIndexCache = false
        errorMessage = nil
        if hadPhotoData {
            PhotoImageManager.purgeCaches()
        }
    }

    /// Drops index records for photos that are no longer accessible (e.g. after narrowing a Limited selection).
    private func pruneIndexToAccessiblePhotos() async {
        let writeToken = indexStore.makeWriteToken()
        let records = await indexStore.loadRecords()
        guard !records.isEmpty else { return }

        let resolved = await service.resolveIndexRecords(records)
        guard resolved.records != records else { return }

        _ = try? await indexStore.save(records: resolved.records, token: writeToken)
    }

    private func stopFullScan() {
        fullScanTask?.cancel()
        fullScanTask = nil
        indexStore.invalidatePendingWrites()
        beginContentUpdate()
        isFullScanInProgress = false
        isShowingFullScanResult = false
        scanProgress = .empty
        settingsStore.loadMode = .quick1000
        loadMode = .quick1000
    }

    private func applyScanProgress(_ progress: PhotoScanProgress, generation: Int) {
        guard isCurrent(generation), isFullScanInProgress else { return }
        scanProgress = progress
    }

    @discardableResult
    private func beginContentUpdate() -> Int {
        contentGeneration += 1
        // A superseded load never reaches its own `isLoading = false`.
        isLoading = false
        return contentGeneration
    }

    private func isCurrent(_ generation: Int) -> Bool {
        generation == contentGeneration
    }

    private func ensureCurrent(_ generation: Int) throws {
        if Task.isCancelled || !isCurrent(generation) {
            throw CancellationError()
        }
    }

    private func updateVisiblePhotos() {
        let inView = PerformanceLogger.measure("annotation candidates update photos=\(photos.count)") {
            LocationUtils.visiblePhotos(
                from: photos,
                in: visibleMapRect,
                fallbackRegion: visibleRegion,
                center: visibleCenter,
                limit: DesignConstants.Map.Cluster.maxInputPhotos
            )
        }
        let annotationCandidatePhotos = inView.photos
        if visiblePhotoCount != inView.totalCount {
            visiblePhotoCount = inView.totalCount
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
        // Keyed on its own flag, not on `visibleRegion == nil`: the map usually reports its first camera change
        // before the photos finish loading. Left at `.automatic`, the map re-frames itself after every annotation
        // update while the annotations are derived from the visible region, and the two can feed each other forever.
        guard !hasPositionedInitialCamera, let region = LocationUtils.region(fitting: photos.map(\.coordinate)) else {
            return
        }

        hasPositionedInitialCamera = true
        cameraPosition = .region(region)
        visibleRegion = region
        visibleCenter = region.center
        lastCameraUpdateRegion = region
        updateVisiblePhotos()
    }

    private func moveCamera(toCurrentLocation coordinate: CLLocationCoordinate2D) {
        let region = MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
        )

        // Photos loaded afterwards must not re-frame the map away from here.
        hasPositionedInitialCamera = true
        focusedPhoto = nil
        selectedPhoto = nil
        cameraPosition = .region(region)
        visibleRegion = region
        visibleMapRect = LocationUtils.mapRectFromRegion(region)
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
