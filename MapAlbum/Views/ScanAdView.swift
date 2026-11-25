import GoogleMobileAds
import OSLog
import SwiftUI
import UIKit
import UserMessagingPlatform

/// One banner on the full scan progress screen, the only place PicTavi shows ads.
/// The ad request carries no photos, photo locations, current location or photo metadata,
/// and the scan never waits for or depends on the ad.
struct ScanAdView: View {
    @Binding var status: ScanAdStatus

    var body: some View {
        if let adUnitID = AdsConfiguration.fullScanBannerAdUnitID, status != .unavailable {
            VStack(spacing: 4) {
                Text("広告")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                BannerAdRepresentable(adUnitID: adUnitID) { didLoad in
                    status = didLoad ? .displayed : .unavailable
                }
                .frame(width: AdSizeBanner.size.width, height: AdSizeBanner.size.height)
            }
            .frame(maxWidth: .infinity)
            // Keep the slot invisible until an ad arrives; a failed load or missing consent removes it entirely.
            .opacity(status == .displayed ? 1 : 0)
            .accessibilityHidden(status != .displayed)
        }
    }
}

enum ScanAdStatus: Equatable {
    case loading
    case displayed
    /// Failed, no consent to request ads, or no ad unit configured.
    case unavailable
}

/// When the completed full scan screen may be closed: after the banner has been on screen for
/// `minimumDisplayDuration`. Without a banner it never holds the user: right away when no ad can be shown,
/// and after `maximumLoadWait` when the banner is still loading.
enum ScanResultCloseGate {
    static func unlockDate(
        completedAt: Date,
        adDisplayedAt: Date?,
        adStatus: ScanAdStatus,
        minimumDisplayDuration: TimeInterval = DesignConstants.ScanAd.minimumDisplayDuration,
        maximumLoadWait: TimeInterval = DesignConstants.ScanAd.maximumLoadWait
    ) -> Date {
        switch adStatus {
        case .unavailable:
            return completedAt
        case .displayed:
            let shownLongEnough = (adDisplayedAt ?? completedAt).addingTimeInterval(minimumDisplayDuration)
            return max(completedAt, shownLongEnough)
        case .loading:
            return completedAt.addingTimeInterval(maximumLoadWait)
        }
    }
}

enum AdsConfiguration {
    /// Each step of the ad flow, for checking a device with Console.app (subsystem = bundle ID, category Ads).
    /// Only SDK status and errors are logged, never anything about the user's photos or location.
    static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "PicTavi", category: "Ads")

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

    /// Ads suitable for general audiences only.
    static let maxAdContentRating = GADMaxAdContentRating.general

    private static var hasStarted = false
    private static var isGatheringConsent = false
    private static var consentWaiters: [(Bool) -> Void] = []

    /// Calls back with whether an ad may be requested. Before the first request it asks Google's User Messaging
    /// Platform whether consent is needed where the device is (for example the EEA, the UK or Switzerland) or
    /// whether a US state opt-out applies, and shows the consent form where it is required. Elsewhere no form is shown.
    /// Runs only when the full scan screen asks for an ad, so app launch sends nothing.
    @MainActor
    static func prepareForAdRequest(_ completion: @escaping (Bool) -> Void) {
        consentWaiters.append(completion)
        guard !isGatheringConsent else { return }
        isGatheringConsent = true

        ConsentInformation.shared.requestConsentInfoUpdate(with: consentRequestParameters()) { updateError in
            Task { @MainActor in
                if let error = updateError as NSError? {
                    logger.error("Consent info update failed: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
                    // Offline or misconfigured: fall back to the consent stored from earlier sessions.
                    finishGatheringConsent()
                    return
                }
                ConsentForm.loadAndPresentIfRequired(from: topViewController()) { formError in
                    if let error = formError as NSError? {
                        logger.error("Consent form failed: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
                    }
                    Task { @MainActor in
                        finishGatheringConsent()
                    }
                }
            }
        }
    }

    private static let privacyOptionsRequiredKey = "adPrivacyOptionsRequired"

    /// Whether the user was in a region where they must be able to change their ad consent later.
    /// UMP reports this only after a consent check in the same session, so the result of the last check is
    /// kept locally; showing the Settings entry then needs no network access.
    static var isPrivacyOptionsEntryRequired: Bool {
        UserDefaults.standard.bool(forKey: privacyOptionsRequiredKey)
    }

    @MainActor
    static func presentPrivacyOptions() {
        // The privacy options form needs consent information from this session.
        ConsentInformation.shared.requestConsentInfoUpdate(with: consentRequestParameters()) { _ in
            Task { @MainActor in
                rememberPrivacyOptionsRequirement()
                presentPrivacyOptionsForm(attemptsLeft: 10)
            }
        }
    }

    /// Right after an update, UMP is still loading the form and reports it as unavailable for a moment.
    @MainActor
    private static func presentPrivacyOptionsForm(attemptsLeft: Int) {
        ConsentForm.presentPrivacyOptionsForm(from: topViewController()) { formError in
            guard let error = formError as NSError?,
                  error.domain == UMPErrorDomain,
                  error.code == FormError.unavailable.rawValue,
                  attemptsLeft > 1 else {
                return
            }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                presentPrivacyOptionsForm(attemptsLeft: attemptsLeft - 1)
            }
        }
    }

    @MainActor
    private static func rememberPrivacyOptionsRequirement() {
        switch ConsentInformation.shared.privacyOptionsRequirementStatus {
        case .required:
            UserDefaults.standard.set(true, forKey: privacyOptionsRequiredKey)
        case .notRequired:
            UserDefaults.standard.set(false, forKey: privacyOptionsRequiredKey)
        default:
            break
        }
    }

    @MainActor
    private static func finishGatheringConsent() {
        rememberPrivacyOptionsRequirement()
        let canRequestAds = ConsentInformation.shared.canRequestAds
        logger.notice("Consent gathered: status \(ConsentInformation.shared.consentStatus.rawValue, privacy: .public), canRequestAds \(canRequestAds, privacy: .public)")
        if canRequestAds {
            startIfNeeded()
        }
        isGatheringConsent = false
        let waiters = consentWaiters
        consentWaiters = []
        waiters.forEach { $0(canRequestAds) }
    }

    @MainActor
    private static func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

        // Non-personalized ads only. PicTavi never asks for App Tracking Transparency.
        let configuration = MobileAds.shared.requestConfiguration
        configuration.publisherPrivacyPersonalizationState = .disabled
        configuration.maxAdContentRating = maxAdContentRating
        if !testDeviceIdentifiers.isEmpty {
            configuration.testDeviceIdentifiers = testDeviceIdentifiers
        }
        logger.notice("Starting the Mobile Ads SDK")
        MobileAds.shared.start { status in
            let states = status.adapterStatusesByClassName
                .map { "\($0.key)=\($0.value.state.rawValue)" }
                .joined(separator: ",")
            logger.notice("Mobile Ads SDK started: \(states, privacy: .public)")
        }
    }

    private static func consentRequestParameters() -> RequestParameters {
        let parameters = RequestParameters()
        #if DEBUG
        // Debug builds only: `-PicTaviConsentGeography EEA|USState|Other` simulates the device location.
        // UMP applies debug settings on simulators and on devices listed as test devices.
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-PicTaviConsentGeography"), index + 1 < arguments.count {
            let debugSettings = DebugSettings()
            switch arguments[index + 1] {
            case "EEA": debugSettings.geography = .EEA
            case "USState": debugSettings.geography = .regulatedUSState
            default: debugSettings.geography = .other
            }
            debugSettings.testDeviceIdentifiers = testDeviceIdentifiers
            parameters.debugSettings = debugSettings
        }
        #endif
        return parameters
    }

    @MainActor
    private static func topViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        var controller = window?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller
    }
}

private struct BannerAdRepresentable: UIViewRepresentable {
    let adUnitID: String
    let onResult: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onResult: onResult)
    }

    func makeUIView(context: Context) -> BannerView {
        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        bannerView.delegate = context.coordinator
        AdsConfiguration.prepareForAdRequest { canRequestAds in
            guard canRequestAds else {
                AdsConfiguration.logger.notice("Banner not requested: no consent to request ads")
                context.coordinator.onResult(false)
                return
            }
            AdsConfiguration.logger.notice("Requesting banner \(adUnitID, privacy: .public)")
            // A plain request: no keywords, content URLs or other targeting data.
            bannerView.load(Request())
        }
        return bannerView
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    final class Coordinator: NSObject, BannerViewDelegate {
        let onResult: (Bool) -> Void

        init(onResult: @escaping (Bool) -> Void) {
            self.onResult = onResult
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            AdsConfiguration.logger.notice("Banner loaded: \(bannerView.responseInfo?.loadedAdNetworkResponseInfo?.adNetworkClassName ?? "unknown", privacy: .public)")
            onResult(true)
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            let error = error as NSError
            AdsConfiguration.logger.error("Banner failed: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
            onResult(false)
        }

        func bannerViewDidRecordImpression(_ bannerView: BannerView) {
            AdsConfiguration.logger.notice("Banner impression recorded")
        }
    }
}
