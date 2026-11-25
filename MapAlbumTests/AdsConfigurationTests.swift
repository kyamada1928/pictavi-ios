import XCTest
@testable import MapAlbum

final class AdsConfigurationTests: XCTestCase {
    private let info = Bundle(for: PhotoMapViewModel.self).infoDictionary ?? [:]

    /// PicTrail serves non-personalized ads without App Tracking Transparency.
    /// Adding a tracking usage description would mean the ATT prompt can be shown.
    func testAppDoesNotDeclareTracking() {
        XCTAssertNil(info["NSUserTrackingUsageDescription"])
    }

    func testAdMobIdentifiersAreConfigured() {
        let appID = info["GADApplicationIdentifier"] as? String
        XCTAssertNotNil(appID)
        XCTAssertFalse(appID?.hasPrefix("$(") ?? true)
        XCTAssertNotNil(AdsConfiguration.fullScanBannerAdUnitID)
    }

    /// A banner unit from another AdMob account would never fill (production) or silently mix test and live IDs.
    func testBannerUnitBelongsToTheSameAdMobAccountAsTheApp() throws {
        let appID = try XCTUnwrap(info["GADApplicationIdentifier"] as? String)
        let unitID = try XCTUnwrap(AdsConfiguration.fullScanBannerAdUnitID)
        let publisher = try XCTUnwrap(appID.split(separator: "~").first)

        XCTAssertEqual(unitID.split(separator: "/").first, publisher)
    }

    func testAdsAreLimitedToGeneralAudiences() {
        XCTAssertEqual(AdsConfiguration.maxAdContentRating, .general)
    }

    func testNoTestDevicesAreConfiguredByDefault() {
        XCTAssertEqual(AdsConfiguration.testDeviceIdentifiers, [])
    }

    func testSKAdNetworkIncludesGoogle() {
        let identifiers = (info["SKAdNetworkItems"] as? [[String: String]] ?? []).compactMap { $0["SKAdNetworkIdentifier"] }
        XCTAssertTrue(identifiers.contains("cstr6suwn9.skadnetwork"))
    }
}

final class ScanResultCloseGateTests: XCTestCase {
    private let completedAt = Date(timeIntervalSinceReferenceDate: 1_000)

    func testClosesRightAwayWhenNoAdCanBeShown() {
        let date = ScanResultCloseGate.unlockDate(completedAt: completedAt, adDisplayedAt: nil, adStatus: .unavailable,
                                                  minimumDisplayDuration: 5, maximumLoadWait: 10)
        XCTAssertEqual(date, completedAt)
    }

    func testWaitsForTheAdToBeShownLongEnough() {
        let date = ScanResultCloseGate.unlockDate(completedAt: completedAt, adDisplayedAt: completedAt.addingTimeInterval(2),
                                                  adStatus: .displayed, minimumDisplayDuration: 5, maximumLoadWait: 10)
        XCTAssertEqual(date, completedAt.addingTimeInterval(7))
    }

    func testTimeShownDuringTheScanCounts() {
        let date = ScanResultCloseGate.unlockDate(completedAt: completedAt, adDisplayedAt: completedAt.addingTimeInterval(-8),
                                                  adStatus: .displayed, minimumDisplayDuration: 5, maximumLoadWait: 10)
        XCTAssertEqual(date, completedAt)
    }

    func testStillLoadingAdHoldsAtMostTheLoadWait() {
        let date = ScanResultCloseGate.unlockDate(completedAt: completedAt, adDisplayedAt: nil, adStatus: .loading,
                                                  minimumDisplayDuration: 5, maximumLoadWait: 10)
        XCTAssertEqual(date, completedAt.addingTimeInterval(10))
    }
}
