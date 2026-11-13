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

    func testSKAdNetworkIncludesGoogle() {
        let identifiers = (info["SKAdNetworkItems"] as? [[String: String]] ?? []).compactMap { $0["SKAdNetworkIdentifier"] }
        XCTAssertTrue(identifiers.contains("cstr6suwn9.skadnetwork"))
    }
}
