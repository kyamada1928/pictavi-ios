import XCTest
@testable import MapAlbum

final class PhotoIndexStoreTests: XCTestCase {
    private var directory: URL!
    private var store: PhotoIndexStore!

    override func setUp() {
        super.setUp()
        directory = Fixtures.temporaryDirectory()
        store = PhotoIndexStore(directoryURL: directory)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: directory)
        super.tearDown()
    }

    func testSaveAndLoadRoundTrip() async throws {
        let records = [Fixtures.record("a", 35), Fixtures.record("b", 36)]

        let accepted = try await store.save(records: records, token: store.makeWriteToken())
        let loaded = await store.loadRecords()

        XCTAssertTrue(accepted)
        XCTAssertEqual(loaded, records)
    }

    func testReloadedIndexIsUnchangedAfterReconcilingWithPhotoKitDates() async throws {
        // Regression: every launch rewrote the whole index because saved dates lost their fractional seconds.
        let photoKitDate = Fixtures.baseDate.addingTimeInterval(0.25)
        try await store.save(records: [Fixtures.record("a", 35, date: photoKitDate)], token: store.makeWriteToken())
        let loaded = await store.loadRecords()

        let reconciled = PhotoIndexReconciler.reconcile(
            loaded,
            with: Fixtures.library(Fixtures.snapshot("a", 35, date: photoKitDate))
        )

        XCTAssertEqual(reconciled, loaded)
    }

    func testSavedIndexIsExcludedFromBackup() async throws {
        try await store.save(records: [Fixtures.record("a", 35)], token: store.makeWriteToken())

        XCTAssertEqual(try isExcludedFromBackup(), true)
    }

    func testLoadingLegacyIndexExcludesItFromBackup() async throws {
        // 1.0 wrote the index without the backup exclusion.
        let url = try store.indexURL()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode([Fixtures.record("a", 35)]).write(to: url)
        XCTAssertEqual(try isExcludedFromBackup(), false)

        let loaded = await store.loadRecords()

        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(try isExcludedFromBackup(), true)
    }

    func testInvalidatedTokenIsRejected() async throws {
        let token = store.makeWriteToken()
        store.invalidatePendingWrites()

        let accepted = try await store.save(records: [Fixtures.record("a", 35)], token: token)
        let loaded = await store.loadRecords()

        XCTAssertFalse(accepted)
        XCTAssertTrue(loaded.isEmpty)
    }

    func testTokenIssuedBeforeAnotherWriteIsRejected() async throws {
        let staleToken = store.makeWriteToken()
        try await store.save(records: [Fixtures.record("new", 35)], token: store.makeWriteToken())

        let accepted = try await store.save(records: [Fixtures.record("old", 36)], token: staleToken)
        let loaded = await store.loadRecords()

        XCTAssertFalse(accepted)
        XCTAssertEqual(loaded.map(\.assetLocalIdentifier), ["new"])
    }

    func testDeleteRemovesFileAndRejectsPendingWrites() async throws {
        try await store.save(records: [Fixtures.record("a", 35)], token: store.makeWriteToken())
        let pendingToken = store.makeWriteToken()

        store.deleteIndex()
        let accepted = try await store.save(records: [Fixtures.record("b", 36)], token: pendingToken)

        XCTAssertFalse(accepted)
        XCTAssertFalse(FileManager.default.fileExists(atPath: try store.indexURL().path))
    }

    private func isExcludedFromBackup() throws -> Bool? {
        try store.indexURL().resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
    }
}
