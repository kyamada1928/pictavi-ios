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
    /// Google sample IDs in this build; Release must be switched to the production IDs before shipping.
    static var fullScanBannerAdUnitID: String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "PicTrailFullScanBannerAdUnitID") as? String,
              !value.isEmpty,
              !value.hasPrefix("$(") else {
            return nil
        }
        return value
    }

    private static var hasStarted = false

    /// Starts the SDK lazily, the first time a scan screen asks for an ad, so app launch sends nothing.
    @MainActor
    static func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

        // Non-personalized ads only. PicTrail never asks for App Tracking Transparency.
        MobileAds.shared.requestConfiguration.publisherPrivacyPersonalizationState = .disabled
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
