import MapKit
import Photos
import XCTest
@testable import MapAlbum

@MainActor
final class PhotoMapViewModelTests: XCTestCase {
    private var directory: URL!
    private var library: MockPhotoLibrary!
    private var store: SpyIndexStore!
    private var defaults: UserDefaults!
    private var defaultsSuiteName: String!

    override func setUp() async throws {
        directory = Fixtures.temporaryDirectory()
        library = MockPhotoLibrary()
        store = SpyIndexStore(directoryURL: directory)
        defaultsSuiteName = "PicTrailTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: defaultsSuiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: defaultsSuiteName)
        try? FileManager.default.removeItem(at: directory)
    }

    private func makeViewModel(mode: PhotoLoadMode = .quick1000) -> PhotoMapViewModel {
        var settings = PhotoLoadSettingsStore(userDefaults: defaults)
        settings.loadMode = mode
        return PhotoMapViewModel(service: library, indexStore: store, settingsStore: settings)
    }

    private var storedMode: PhotoLoadMode {
        PhotoLoadSettingsStore(userDefaults: defaults).loadMode
    }

    // MARK: - F01 Full scan cancellation

    func testCancelledScanIsNeitherSavedNorShown() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        let gate = Gate()
        library.scanPlans = [.init(records: [Fixtures.record("a", 35), Fixtures.record("b", 36)], gate: gate)]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 1 }
        viewModel.cancelFullScan()

        XCTAssertFalse(viewModel.isFullScanInProgress)
        XCTAssertEqual(viewModel.loadMode, .quick1000)

        gate.open()
        await waitUntil { self.library.scanFinishedCount == 1 }
        await settle()

        XCTAssertEqual(store.acceptedSaveCount, 0)
        XCTAssertFalse(try store.indexFileExists())
        XCTAssertFalse(viewModel.didLoadFromIndexCache)
        XCTAssertEqual(viewModel.loadMode, .quick1000)
        XCTAssertEqual(storedMode, .quick1000)
        XCTAssertFalse(viewModel.isFullScanInProgress)
        XCTAssertEqual(viewModel.scanProgress, .empty, "progress from the cancelled scan must be ignored")
    }

    func testRescanAfterCancelIsNotDisturbedByStaleScan() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        let staleGate = Gate()
        let currentGate = Gate()
        library.scanPlans = [
            .init(records: [Fixtures.record("a", 35)], gate: staleGate),
            .init(records: [Fixtures.record("a", 35), Fixtures.record("b", 36)], gate: currentGate)
        ]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 1 }
        viewModel.cancelFullScan()
        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 2 }

        staleGate.open()
        await waitUntil { self.library.scanFinishedCount == 1 }
        await settle()

        XCTAssertTrue(viewModel.isFullScanInProgress, "the stale scan must not end the new scan")
        XCTAssertEqual(store.acceptedSaveCount, 0)

        currentGate.open()
        await waitUntil { !viewModel.isFullScanInProgress }

        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "b"])
        XCTAssertTrue(viewModel.didLoadFromIndexCache)
        XCTAssertEqual(viewModel.loadMode, .fullScan)
        XCTAssertEqual(store.acceptedSaveCount, 1)
        let storedIDs = await store.storedIDs()
        XCTAssertEqual(storedIDs, ["a", "b"])
    }

    func testCancellationReachesDetachedWorker() async throws {
        let parent = Task {
            try await CancellableWork.run(priority: .userInitiated) { () -> Bool in
                let deadline = Date().addingTimeInterval(2)
                while Date() < deadline {
                    if Task.isCancelled { return true }
                    try? await Task.sleep(nanoseconds: 1_000_000)
                }
                return false
            }
        }
        parent.cancel()

        let workerSawCancellation = try await parent.value

        XCTAssertTrue(workerSawCancellation)
    }

    // MARK: - Scan result screen (keeps the scan screen's banner up after a fast scan)

    func testCompletedScanShowsResultUntilDismissed() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        library.scanPlans = [.init(records: [Fixtures.record("a", 35), Fixtures.record("b", 36)], gate: nil)]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        XCTAssertFalse(viewModel.isShowingFullScanResult)
        await waitUntil { !viewModel.isFullScanInProgress }

        XCTAssertTrue(viewModel.isShowingFullScanResult)
        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "b"], "results are applied without waiting for the screen to close")
        XCTAssertEqual(viewModel.scanProgress.locatedPhotoCount, 2)

        viewModel.dismissFullScanResult()
        XCTAssertFalse(viewModel.isShowingFullScanResult)
        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "b"])
        XCTAssertEqual(viewModel.loadMode, .fullScan)
    }

    func testCancelledScanDoesNotShowResult() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35))
        let gate = Gate()
        library.scanPlans = [.init(records: [Fixtures.record("a", 35)], gate: gate)]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 1 }
        viewModel.cancelFullScan()
        gate.open()
        await waitUntil { self.library.scanFinishedCount == 1 }
        await settle()

        XCTAssertFalse(viewModel.isFullScanInProgress)
        XCTAssertFalse(viewModel.isShowingFullScanResult)
    }

    // MARK: - F09 Load mode race

    func testSwitchingToQuickWhileIndexLoadsKeepsQuickResult() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        try await store.seed([Fixtures.record("a", 35), Fixtures.record("b", 36)])
        let loadGate = Gate()
        store.loadGate = loadGate
        let viewModel = makeViewModel(mode: .fullScan)

        let fullLoad = Task { await viewModel.loadPhotos() }
        await waitUntil { self.store.loadStartedCount == 1 }

        viewModel.setLoadMode(.quick1000)
        await waitUntil { self.library.fetchCount == 1 && !viewModel.isLoading }

        loadGate.open()
        await fullLoad.value

        XCTAssertEqual(viewModel.loadMode, .quick1000)
        XCTAssertFalse(viewModel.didLoadFromIndexCache, "the superseded index load must not replace quick mode results")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "b"])
    }

    // MARK: - F02 GPS changes

    func testIndexLoadDropsRemovedGPSAndRefreshesChangedGPS() async throws {
        let movedDate = Fixtures.baseDate.addingTimeInterval(60)
        try await store.seed([Fixtures.record("a", 35), Fixtures.record("b", 36), Fixtures.record("c", 37)])
        library.library = Fixtures.library(
            Fixtures.snapshot("a", 35),
            Fixtures.snapshot("b", nil),
            Fixtures.snapshot("c", 38, date: movedDate)
        )
        let viewModel = makeViewModel(mode: .fullScan)

        await viewModel.refreshAuthorizationStatus()

        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "c"])
        XCTAssertEqual(viewModel.photos.last?.coordinate.latitude, 38)
        XCTAssertEqual(viewModel.photos.last?.creationDate, movedDate)
        let stored = await store.base.loadRecords()
        XCTAssertEqual(stored.map(\.assetLocalIdentifier), ["a", "c"])
        XCTAssertEqual(stored.last?.latitude, 38)
        XCTAssertEqual(stored.first, Fixtures.record("a", 35), "unchanged records are kept as they were")
    }

    // MARK: - F03 Photo access changes

    func testLimitedSelectionChangeIsReflectedAndPrunesIndex() async throws {
        library.status = .limited
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        // Left over from an earlier full-access scan.
        try await store.seed([Fixtures.record("a", 35), Fixtures.record("b", 36), Fixtures.record("x", 39)])
        let viewModel = makeViewModel()

        await viewModel.refreshAuthorizationStatus()

        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "b"])
        var storedIDs = await store.storedIDs()
        XCTAssertEqual(storedIDs, ["a", "b"])

        // The user deselects "a" and selects "c" in the Limited picker.
        library.library = Fixtures.library(Fixtures.snapshot("b", 36), Fixtures.snapshot("c", 37))
        await viewModel.reloadAfterPhotoAccessChange()

        XCTAssertEqual(viewModel.photos.map(\.id), ["b", "c"])
        storedIDs = await store.storedIDs()
        XCTAssertEqual(storedIDs, ["b"])
    }

    func testNarrowingToLimitedKeepsAccessibleIndexEntries() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36), Fixtures.snapshot("c", 37))
        try await store.seed([Fixtures.record("a", 35), Fixtures.record("b", 36), Fixtures.record("c", 37)])
        let viewModel = makeViewModel(mode: .fullScan)
        await viewModel.refreshAuthorizationStatus()
        XCTAssertEqual(viewModel.photos.count, 3)
        viewModel.focus(on: viewModel.photos[1])

        library.status = .limited
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("c", 37))
        await viewModel.handleAppDidBecomeActive()

        XCTAssertEqual(viewModel.authorizationStatus, .limited)
        XCTAssertEqual(viewModel.photos.map(\.id), ["a", "c"])
        XCTAssertNil(viewModel.focusedPhoto, "a photo that left the selection must not stay focused")
        XCTAssertEqual(viewModel.loadMode, .fullScan)
        let storedIDs = await store.storedIDs()
        XCTAssertEqual(storedIDs, ["a", "c"])
    }

    func testDeniedAccessClearsMemoryAndDeletesIndex() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        try await store.seed([Fixtures.record("a", 35), Fixtures.record("b", 36)])
        let viewModel = makeViewModel(mode: .fullScan)
        await viewModel.refreshAuthorizationStatus()
        XCTAssertEqual(viewModel.photos.count, 2)

        library.status = .denied
        await viewModel.handleAppDidBecomeActive()

        XCTAssertEqual(viewModel.authorizationState, .denied)
        XCTAssertTrue(viewModel.photos.isEmpty)
        XCTAssertTrue(viewModel.visiblePhotos.isEmpty)
        XCTAssertEqual(viewModel.visiblePhotoCount, 0)
        XCTAssertTrue(viewModel.annotationItems.isEmpty)
        XCTAssertFalse(viewModel.didLoadFromIndexCache)
        XCTAssertEqual(viewModel.loadMode, .quick1000)
        XCTAssertFalse(try store.indexFileExists())
    }

    func testDeniedAtLaunchRemovesLeftoverIndex() async throws {
        try await store.seed([Fixtures.record("a", 35)])
        library.status = .denied
        let viewModel = makeViewModel(mode: .fullScan)

        await viewModel.refreshAuthorizationStatus()

        XCTAssertEqual(viewModel.authorizationState, .denied)
        XCTAssertFalse(try store.indexFileExists())
    }

    func testScanRunningWhenAccessIsRevokedCannotSaveIndex() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35))
        let gate = Gate()
        library.scanPlans = [.init(records: [Fixtures.record("a", 35)], gate: gate)]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 1 }
        library.status = .denied
        await viewModel.handleAppDidBecomeActive()

        gate.open()
        await waitUntil { self.library.scanFinishedCount == 1 }
        await settle()

        XCTAssertEqual(store.acceptedSaveCount, 0)
        XCTAssertFalse(try store.indexFileExists())
        XCTAssertTrue(viewModel.photos.isEmpty)
        XCTAssertFalse(viewModel.isFullScanInProgress)
    }

    func testOnlyReturningFromBackgroundRechecksAccess() async throws {
        library.status = .limited
        library.library = Fixtures.library(Fixtures.snapshot("a", 35))
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()
        XCTAssertEqual(library.fetchCount, 1)

        // Notification Center / Control Center: inactive -> active without leaving the app.
        await viewModel.handleScenePhaseChange(.inactive)
        await viewModel.handleScenePhaseChange(.active)
        XCTAssertEqual(library.fetchCount, 1)

        // Round trip through the Settings app.
        await viewModel.handleScenePhaseChange(.inactive)
        await viewModel.handleScenePhaseChange(.background)
        await viewModel.handleScenePhaseChange(.inactive)
        await viewModel.handleScenePhaseChange(.active)
        XCTAssertEqual(library.fetchCount, 2)
    }

    func testLimitedForegroundDuringScanKeepsScanAndSavesOnlySelectedPhotos() async throws {
        library.status = .limited
        library.library = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))
        let gate = Gate()
        library.scanPlans = [.init(records: [Fixtures.record("a", 35), Fixtures.record("b", 36)], gate: gate)]
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        viewModel.startFullScan()
        await waitUntil { self.library.scanStartedCount == 1 }
        // The user deselects "b" in Settings while the scan runs, then returns.
        library.library = Fixtures.library(Fixtures.snapshot("a", 35))
        await viewModel.handleAppDidBecomeActive()

        XCTAssertTrue(viewModel.isFullScanInProgress, "an unchanged Limited status must not cancel the scan")

        gate.open()
        await waitUntil { !viewModel.isFullScanInProgress }

        XCTAssertEqual(viewModel.photos.map(\.id), ["a"])
        let storedIDs = await store.storedIDs()
        XCTAssertEqual(storedIDs, ["a"])
    }

    func testForegroundWithUnchangedFullAccessDoesNotReload() async throws {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35))
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()
        XCTAssertEqual(library.fetchCount, 1)

        await viewModel.handleAppDidBecomeActive()

        XCTAssertEqual(library.fetchCount, 1)
        XCTAssertEqual(viewModel.photos.map(\.id), ["a"])
    }

    // MARK: - REPUB-037 Map camera feedback loop

    func testLoadedPhotosPositionCameraEvenIfMapReportedCameraFirst() async {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35, 135), Fixtures.snapshot("b", 36, 136))
        let viewModel = makeViewModel()
        // The map reports its first camera position before the photos finish loading.
        let early = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 10, longitude: 10),
            span: MKCoordinateSpan(latitudeDelta: 80, longitudeDelta: 80)
        )
        viewModel.updateVisibleMapRect(LocationUtils.mapRectFromRegion(early), region: early)

        await viewModel.refreshAuthorizationStatus()

        // Left at `.automatic`, the map would re-frame to every annotation update and loop.
        XCTAssertNotNil(viewModel.cameraPosition.region)
    }

    func testReloadDoesNotMoveCameraAgain() async {
        library.library = Fixtures.library(Fixtures.snapshot("a", 35, 135), Fixtures.snapshot("b", 36, 136))
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()
        let userRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 35, longitude: 135),
            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
        viewModel.cameraPosition = .region(userRegion)

        library.library = Fixtures.library(Fixtures.snapshot("a", 35, 135), Fixtures.snapshot("c", 60, 10))
        await viewModel.loadPhotos()

        XCTAssertEqual(viewModel.cameraPosition.region?.center.latitude, 35)
        XCTAssertEqual(viewModel.cameraPosition.region?.span.latitudeDelta, 0.5)
    }

    // MARK: - Visible photo count

    func testVisiblePhotoCountCountsEveryPhotoInViewNotJustTheTray() async {
        let inView = (0..<50).map { Fixtures.snapshot("in\($0)", 35 + Double($0) * 0.001, 135) }
        let outOfView = (0..<5).map { Fixtures.snapshot("out\($0)", -30, -60) }
        library.library = Dictionary(uniqueKeysWithValues: (inView + outOfView).map { ($0.localIdentifier, $0) })
        let viewModel = makeViewModel()
        await viewModel.refreshAuthorizationStatus()

        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 35.025, longitude: 135),
            span: MKCoordinateSpan(latitudeDelta: 1, longitudeDelta: 1)
        )
        viewModel.updateVisibleMapRect(LocationUtils.mapRectFromRegion(region), region: region)

        // The tray shows a few nearby photos; 「この範囲」 counts every photo in view.
        XCTAssertEqual(viewModel.visiblePhotos.count, DesignConstants.Tray.maxVisiblePhotos)
        XCTAssertEqual(viewModel.visiblePhotoCount, 50)
    }
}
