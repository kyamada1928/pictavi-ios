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

@MainActor
final class ScanBannerAdTests: XCTestCase {
    private var requestCount = 0

    private func makeAd(adUnitID: String? = "ca-app-pub-3940256099942544/2435281174") -> ScanBannerAd {
        ScanBannerAd(adUnitID: adUnitID) { [weak self] _, _ in
            self?.requestCount += 1
        }
    }

    func testNothingIsRequestedBeforeAFullScan() {
        let ad = makeAd()

        XCTAssertEqual(ad.status, .idle)
        XCTAssertNil(ad.bannerView)
        XCTAssertFalse(MapAdSlotView.isVisible(for: ad.status))
        XCTAssertEqual(requestCount, 0)
    }

    func testScanStartRequestsOnceAndKeepsTheSlot() {
        let ad = makeAd()

        ad.beginScanSession()

        XCTAssertEqual(ad.status, .loading)
        XCTAssertNotNil(ad.bannerView)
        XCTAssertTrue(MapAdSlotView.isVisible(for: ad.status))
        XCTAssertEqual(requestCount, 1)
    }

    func testRescanReusesTheShownBannerWithoutANewRequest() {
        let ad = makeAd()
        ad.beginScanSession()
        let banner = ad.bannerView
        ad.receiveLoadResult(didLoad: true)

        ad.beginScanSession()
        ad.beginScanSession()

        XCTAssertEqual(ad.status, .displayed)
        XCTAssertTrue(ad.bannerView === banner)
        XCTAssertEqual(requestCount, 1)
    }

    func testNoRequestWhileOneIsInFlight() {
        let ad = makeAd()
        ad.beginScanSession()

        ad.beginScanSession()

        XCTAssertEqual(requestCount, 1)
    }

    func testFailureRemovesTheSlotAndOnlyTheNextScanTriesAgain() {
        let ad = makeAd()
        ad.beginScanSession()
        let banner = ad.bannerView

        ad.receiveLoadResult(didLoad: false)
        XCTAssertEqual(ad.status, .unavailable)
        XCTAssertFalse(MapAdSlotView.isVisible(for: ad.status))
        XCTAssertEqual(requestCount, 1)

        ad.beginScanSession()
        XCTAssertEqual(ad.status, .loading)
        XCTAssertTrue(ad.bannerView === banner)
        XCTAssertEqual(requestCount, 2)
    }

    func testFailedRefreshKeepsTheShownBanner() {
        let ad = makeAd()
        ad.beginScanSession()
        ad.receiveLoadResult(didLoad: true)

        ad.receiveLoadResult(didLoad: false)

        XCTAssertEqual(ad.status, .displayed)
    }

    func testNoAdUnitNeverRequests() {
        let ad = makeAd(adUnitID: nil)

        ad.beginScanSession()

        XCTAssertEqual(ad.status, .unavailable)
        XCTAssertNil(ad.bannerView)
        XCTAssertEqual(requestCount, 0)
    }
}
