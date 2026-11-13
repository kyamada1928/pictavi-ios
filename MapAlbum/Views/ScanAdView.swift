import GoogleMobileAds
import SwiftUI
import UIKit

/// One banner on the full scan progress screen, the only place PicTrail shows ads.
/// The ad request carries no photos, photo locations, current location or photo metadata,
/// and the scan never waits for or depends on the ad.
struct ScanAdView: View {
    @State private var loadState: AdLoadState = .loading

    var body: some View {
        if let adUnitID = AdsConfiguration.fullScanBannerAdUnitID, loadState != .failed {
            VStack(spacing: 4) {
                Text("広告")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                BannerAdRepresentable(adUnitID: adUnitID) { didLoad in
                    loadState = didLoad ? .loaded : .failed
                }
                .frame(width: AdSizeBanner.size.width, height: AdSizeBanner.size.height)
            }
            .frame(maxWidth: .infinity)
            // Keep the slot invisible until an ad arrives; a failed load removes it entirely.
            .opacity(loadState == .loaded ? 1 : 0)
            .accessibilityHidden(loadState != .loaded)
        }
    }
}

private enum AdLoadState {
    case loading
    case loaded
    case failed
}

enum AdsConfiguration {
    /// Production unit in Release, Google's sample unit in Debug and in QA builds (`scripts/build_qa_app.sh`).
    static var fullScanBannerAdUnitID: String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PicTrailFullScanBannerAdUnitID") as? String,
              !value.isEmpty,
              !value.hasPrefix("$(") else {
            return nil
        }
        return value
    }

    /// Hashed device IDs that receive test ads even with the production ad unit. Empty in submitted builds;
    /// set `PICTRAIL_AD_TEST_DEVICE_IDENTIFIERS` (comma separated) only for on-device checks.
    static var testDeviceIdentifiers: [String] {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PicTrailAdTestDeviceIdentifiers") as? String,
              !value.hasPrefix("$(") else {
            return []
        }
        return value.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private static var hasStarted = false

    /// Starts the SDK lazily, the first time a scan screen asks for an ad, so app launch sends nothing.
    @MainActor
    static func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

        // Non-personalized ads only. PicTrail never asks for App Tracking Transparency.
        MobileAds.shared.requestConfiguration.publisherPrivacyPersonalizationState = .disabled
        if !testDeviceIdentifiers.isEmpty {
            MobileAds.shared.requestConfiguration.testDeviceIdentifiers = testDeviceIdentifiers
        }
        MobileAds.shared.start(completionHandler: nil)
    }
}

private struct BannerAdRepresentable: UIViewRepresentable {
    let adUnitID: String
    let onResult: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onResult: onResult)
    }

    func makeUIView(context: Context) -> BannerView {
        AdsConfiguration.startIfNeeded()

        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        bannerView.delegate = context.coordinator
        // A plain request: no keywords, content URLs or other targeting data.
        bannerView.load(Request())
        return bannerView
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    final class Coordinator: NSObject, BannerViewDelegate {
        private let onResult: (Bool) -> Void

        init(onResult: @escaping (Bool) -> Void) {
            self.onResult = onResult
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            onResult(true)
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            onResult(false)
        }
    }
}
