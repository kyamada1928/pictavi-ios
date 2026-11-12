import XCTest
@testable import MapAlbum

final class PhotoIndexReconcilerTests: XCTestCase {
    private let now = Fixtures.baseDate.addingTimeInterval(86_400)

    func testDropsDeletedOrInaccessiblePhotos() {
        let records = [Fixtures.record("a", 35), Fixtures.record("gone", 36)]
        let snapshots = Fixtures.library(Fixtures.snapshot("a", 35))

        let result = PhotoIndexReconciler.reconcile(records, with: snapshots, now: now)

        XCTAssertEqual(result.map(\.assetLocalIdentifier), ["a"])
    }

    func testDropsPhotosWhoseGPSWasRemoved() {
        let records = [Fixtures.record("a", 35), Fixtures.record("b", 36)]
        let snapshots = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", nil))

        let result = PhotoIndexReconciler.reconcile(records, with: snapshots, now: now)

        XCTAssertEqual(result.map(\.assetLocalIdentifier), ["a"])
    }

    func testRefreshesChangedLocationAndDate() {
        let newDate = Fixtures.baseDate.addingTimeInterval(3_600)
        let records = [Fixtures.record("a", 35, 135)]
        let snapshots = Fixtures.library(Fixtures.snapshot("a", 40, 140, date: newDate))

        let result = PhotoIndexReconciler.reconcile(records, with: snapshots, now: now)

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].latitude, 40)
        XCTAssertEqual(result[0].longitude, 140)
        XCTAssertEqual(result[0].creationDate, newDate)
        XCTAssertEqual(result[0].lastIndexedAt, now)
    }

    func testKeepsUnchangedRecordsIdenticalAndInOrder() {
        let records = [Fixtures.record("b", 36), Fixtures.record("a", 35)]
        let snapshots = Fixtures.library(Fixtures.snapshot("a", 35), Fixtures.snapshot("b", 36))

        let result = PhotoIndexReconciler.reconcile(records, with: snapshots, now: now)

        XCTAssertEqual(result, records)
    }

    func testIgnoresSubSecondDateDifferenceFromStoredIndex() {
        // The index stores whole seconds; PhotoKit reports fractional seconds.
        let records = [Fixtures.record("a", 35)]
        let snapshots = Fixtures.library(Fixtures.snapshot("a", 35, date: Fixtures.baseDate.addingTimeInterval(0.9)))

        let result = PhotoIndexReconciler.reconcile(records, with: snapshots, now: now)

        XCTAssertEqual(result, records)
    }
}
