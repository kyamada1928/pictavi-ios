import CoreLocation
import Foundation
import Photos
import XCTest
@testable import MapAlbum

/// Suspends callers until opened, so tests can hold async work at a precise point.
final class Gate: @unchecked Sendable {
    private let lock = NSLock()
    private var isOpen = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        await withCheckedContinuation { continuation in
            lock.lock()
            if isOpen {
                lock.unlock()
                continuation.resume()
                return
            }
            waiters.append(continuation)
            lock.unlock()
        }
    }

    func open() {
        lock.lock()
        isOpen = true
        let pending = waiters
        waiters = []
        lock.unlock()
        pending.forEach { $0.resume() }
    }
}

/// In-memory photo library. Scans deliberately ignore cancellation (worst case for the caller).
final class MockPhotoLibrary: PhotoLibraryProviding, @unchecked Sendable {
    struct ScanPlan {
        let records: [PhotoIndexRecord]
        let gate: Gate?
    }

    private let lock = NSLock()
    private var _status: PHAuthorizationStatus = .authorized
    private var _library: [String: PhotoAssetSnapshot] = [:]
    private var _scanPlans: [ScanPlan] = []
    private var _scanStartedCount = 0
    private var _scanFinishedCount = 0
    private var _fetchCount = 0

    var status: PHAuthorizationStatus {
        get { lock.withLock { _status } }
        set { lock.withLock { _status = newValue } }
    }

    /// Photos the app can currently access, keyed by local identifier.
    var library: [String: PhotoAssetSnapshot] {
        get { lock.withLock { _library } }
        set { lock.withLock { _library = newValue } }
    }

    var scanPlans: [ScanPlan] {
        get { lock.withLock { _scanPlans } }
        set { lock.withLock { _scanPlans = newValue } }
    }

    var scanStartedCount: Int { lock.withLock { _scanStartedCount } }
    var scanFinishedCount: Int { lock.withLock { _scanFinishedCount } }
    var fetchCount: Int { lock.withLock { _fetchCount } }

    func currentAuthorizationStatus() -> PHAuthorizationStatus {
        status
    }

    func requestAuthorization() async -> PHAuthorizationStatus {
        status
    }

    func fetchLocationPhotos(limit: Int) async -> [PhotoAssetItem] {
        lock.withLock { _fetchCount += 1 }
        return library.values
            .filter { $0.coordinate != nil }
            .sorted { $0.localIdentifier < $1.localIdentifier }
            .prefix(limit)
            .map(Self.item(from:))
    }

    func scanLocationPhotoIndex(
        progressHandler: @escaping ScanProgressHandler
    ) async throws -> [PhotoIndexRecord] {
        let plan: ScanPlan = lock.withLock {
            let plan = _scanPlans[_scanStartedCount]
            _scanStartedCount += 1
            return plan
        }

        progressHandler(PhotoScanProgress(scannedCount: 0, totalCount: plan.records.count, locatedPhotoCount: 0))
        await plan.gate?.wait()
        progressHandler(
            PhotoScanProgress(
                scannedCount: plan.records.count,
                totalCount: plan.records.count,
                locatedPhotoCount: plan.records.count
            )
        )

        lock.withLock { _scanFinishedCount += 1 }
        return plan.records
    }

    func resolveIndexRecords(_ records: [PhotoIndexRecord]) async -> ResolvedPhotoIndex {
        let snapshots = library
        let reconciled = PhotoIndexReconciler.reconcile(records, with: snapshots)
        let items = reconciled.compactMap { record in
            snapshots[record.assetLocalIdentifier].map(Self.item(from:))
        }
        return ResolvedPhotoIndex(items: items, records: reconciled)
    }

    private static func item(from snapshot: PhotoAssetSnapshot) -> PhotoAssetItem {
        PhotoAssetItem(
            id: snapshot.localIdentifier,
            coordinate: snapshot.coordinate ?? CLLocationCoordinate2D(),
            creationDate: snapshot.creationDate,
            mockTitle: snapshot.localIdentifier,
            mockHue: 0
        )
    }
}

/// Wraps the real file-backed store and records how it was used.
final class SpyIndexStore: PhotoIndexStoring, @unchecked Sendable {
    let base: PhotoIndexStore
    private let lock = NSLock()
    private var _acceptedSaveCount = 0
    private var _deleteCount = 0
    private var _loadStartedCount = 0
    private var _loadGate: Gate?

    init(directoryURL: URL) {
        base = PhotoIndexStore(directoryURL: directoryURL)
    }

    var acceptedSaveCount: Int { lock.withLock { _acceptedSaveCount } }
    var deleteCount: Int { lock.withLock { _deleteCount } }
    var loadStartedCount: Int { lock.withLock { _loadStartedCount } }
    var loadGate: Gate? {
        get { lock.withLock { _loadGate } }
        set { lock.withLock { _loadGate = newValue } }
    }

    func makeWriteToken() -> PhotoIndexWriteToken {
        base.makeWriteToken()
    }

    func loadRecords() async -> [PhotoIndexRecord] {
        let gate: Gate? = lock.withLock {
            _loadStartedCount += 1
            return _loadGate
        }
        await gate?.wait()
        return await base.loadRecords()
    }

    @discardableResult
    func save(records: [PhotoIndexRecord], token: PhotoIndexWriteToken) async throws -> Bool {
        let accepted = try await base.save(records: records, token: token)
        if accepted {
            lock.withLock { _acceptedSaveCount += 1 }
        }
        return accepted
    }

    func invalidatePendingWrites() {
        base.invalidatePendingWrites()
    }

    func deleteIndex() {
        lock.withLock { _deleteCount += 1 }
        base.deleteIndex()
    }

    /// Writes records directly, as an earlier app session would have.
    func seed(_ records: [PhotoIndexRecord]) async throws {
        try await base.save(records: records, token: base.makeWriteToken())
    }

    func storedIDs() async -> [String] {
        await base.loadRecords().map(\.assetLocalIdentifier)
    }

    func indexFileExists() throws -> Bool {
        FileManager.default.fileExists(atPath: try base.indexURL().path)
    }
}

enum Fixtures {
    static let baseDate = Date(timeIntervalSince1970: 1_700_000_000)

    static func snapshot(_ id: String, _ latitude: Double?, _ longitude: Double? = nil, date: Date = baseDate) -> PhotoAssetSnapshot {
        PhotoAssetSnapshot(
            localIdentifier: id,
            coordinate: latitude.map { CLLocationCoordinate2D(latitude: $0, longitude: longitude ?? $0) },
            creationDate: date
        )
    }

    static func record(_ id: String, _ latitude: Double, _ longitude: Double? = nil, date: Date = baseDate, indexedAt: Date = baseDate) -> PhotoIndexRecord {
        PhotoIndexRecord(
            assetLocalIdentifier: id,
            creationDate: date,
            latitude: latitude,
            longitude: longitude ?? latitude,
            lastIndexedAt: indexedAt
        )
    }

    static func library(_ snapshots: PhotoAssetSnapshot...) -> [String: PhotoAssetSnapshot] {
        Dictionary(uniqueKeysWithValues: snapshots.map { ($0.localIdentifier, $0) })
    }

    static func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("PicTrailTests-\(UUID().uuidString)", isDirectory: true)
    }
}

@MainActor
func waitUntil(
    timeout: TimeInterval = 3,
    file: StaticString = #filePath,
    line: UInt = #line,
    _ condition: () -> Bool
) async {
    let deadline = Date().addingTimeInterval(timeout)
    while !condition() {
        if Date() > deadline {
            XCTFail("Timed out waiting for condition", file: file, line: line)
            return
        }
        try? await Task.sleep(nanoseconds: 5_000_000)
    }
}

/// Gives already-scheduled continuations a chance to run before asserting that something did NOT happen.
@MainActor
func settle() async {
    try? await Task.sleep(nanoseconds: 200_000_000)
}
