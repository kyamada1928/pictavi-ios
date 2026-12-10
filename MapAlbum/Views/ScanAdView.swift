import GoogleMobileAds
import OSLog
import SwiftUI
import UIKit
import UserMessagingPlatform

/// The full scan banner, the only ad in PicTavi. It is requested when a full scan starts and the same banner
/// then stays with the user: on the scan screen while it is up, and in the ad slot below the map after it closes.
/// Moving between the two never discards or re-requests it. Launches that only show the saved index never start it.
/// The ad request carries no photos, photo locations, current location or photo metadata,
/// and the scan never waits for or depends on the ad.
@MainActor
final class ScanBannerAd: ObservableObject {
    static let shared = ScanBannerAd()

    enum Status: Equatable {
        /// No full scan has started in this process: nothing requested, no ad slot.
        case idle
        case loading
        case displayed
        /// Failed, no fill, offline, no consent to request ads, or no ad unit configured.
        case unavailable
    }

    @Published private(set) var status: Status = .idle
    private(set) var bannerView: BannerView?

    private let adUnitID: String?
    private let requestAd: @MainActor (ScanBannerAd, BannerView) -> Void
    private var delegate: BannerDelegate?

    init(
        adUnitID: String? = AdsConfiguration.fullScanBannerAdUnitID,
        requestAd: @escaping @MainActor (ScanBannerAd, BannerView) -> Void = ScanBannerAd.requestAfterConsent
    ) {
        self.adUnitID = adUnitID
        self.requestAd = requestAd
    }

    /// Called each time a full scan starts. Sends at most one request per scan: none while a request is in flight
    /// or a banner is showing (the SDK refreshes it), and one new try after a failure.
    func beginScanSession() {
        guard status == .idle || status == .unavailable else { return }
        guard let adUnitID else {
            status = .unavailable
            return
        }

        let bannerView = bannerView ?? makeBannerView(adUnitID: adUnitID)
        status = .loading
        requestAd(self, bannerView)
    }

    /// The result of the latest request. A failed refresh of a banner that is already showing keeps it showing.
    func receiveLoadResult(didLoad: Bool) {
        if didLoad {
            status = .displayed
        } else if status == .loading {
            status = .unavailable
        }
    }

    private func makeBannerView(adUnitID: String) -> BannerView {
        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        let delegate = BannerDelegate(owner: self)
        bannerView.delegate = delegate
        // Estimated earnings for each paid impression, as reported by the SDK. Needs impression-level ad revenue
        // turned on in the AdMob account; a loaded banner or a recorded impression is not counted as earnings.
        bannerView.paidEventHandler = { value in
            AdsConfiguration.logger.notice("Banner paid event: \(value.value.stringValue, privacy: .public) \(value.currencyCode, privacy: .public) precision \(value.precision.rawValue, privacy: .public)")
        }
        self.delegate = delegate
        self.bannerView = bannerView
        return bannerView
    }

    /// Asks for consent where required, then loads the banner.
    static func requestAfterConsent(_ ad: ScanBannerAd, _ bannerView: BannerView) {
        AdsConfiguration.prepareForAdRequest { canRequestAds in
            guard canRequestAds else {
                AdsConfiguration.logger.notice("Banner not requested: no consent to request ads")
                MainActor.assumeIsolated {
                    ad.receiveLoadResult(didLoad: false)
                }
                return
            }
            AdsConfiguration.logger.notice("Requesting banner \(bannerView.adUnitID ?? "", privacy: .public)")
            // A plain request: no keywords, content URLs or other targeting data.
            bannerView.load(Request())
        }
    }
}

/// The banner on the full scan screen. Invisible until an ad arrives; removed when none can be shown.
struct ScanAdView: View {
    @ObservedObject var ad: ScanBannerAd = .shared

    var body: some View {
        if let bannerView = ad.bannerView, ad.status == .loading || ad.status == .displayed {
            VStack(spacing: 4) {
                Text("広告")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                BannerHost(bannerView: bannerView, isActive: true)
                    .frame(width: AdSizeBanner.size.width, height: AdSizeBanner.size.height)
            }
            .frame(maxWidth: .infinity)
            .opacity(ad.status == .displayed ? 1 : 0)
            .accessibilityHidden(ad.status != .displayed)
        }
    }
}

/// The ad slot below the map, after a full scan in this session. The space is kept while the banner loads,
/// so nothing moves under the user's finger when it arrives, and is removed when no ad can be shown.
struct MapAdSlotView: View {
    @ObservedObject var ad: ScanBannerAd = .shared
    /// False while the scan screen is up and holds the banner.
    let isActive: Bool

    static func isVisible(for status: ScanBannerAd.Status) -> Bool {
        status == .loading || status == .displayed
    }

    var body: some View {
        if let bannerView = ad.bannerView, Self.isVisible(for: ad.status) {
            VStack(spacing: 0) {
                Divider()
                VStack(spacing: 2) {
                    Text("広告")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .dynamicTypeSize(...DynamicTypeSize.large)

                    BannerHost(bannerView: bannerView, isActive: isActive)
                        .frame(width: AdSizeBanner.size.width, height: AdSizeBanner.size.height)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, DesignConstants.ScanAd.mapSlotTopPadding)
                // Extra room above the tab bar, so a tab tap does not land on the ad.
                .padding(.bottom, DesignConstants.ScanAd.mapSlotBottomPadding)
                .opacity(ad.status == .displayed ? 1 : 0)
                .accessibilityHidden(ad.status != .displayed)
            }
            .background(Color(.systemBackground))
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
    /// Runs only when a full scan starts, so app launch sends nothing.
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
                presentConsentFormIfRequired()
            }
        }
    }

    /// Shows the consent form where it is required. The form is presented from its own window, not from the scan
    /// screen: if the scan ends (for example with an error) while the form is up, closing the scan screen must not
    /// take the form with it, or UMP may never call back and the ad slot would wait for the rest of the process.
    @MainActor
    private static func presentConsentFormIfRequired() {
        guard ConsentInformation.shared.consentStatus == .required else {
            finishGatheringConsent()
            return
        }
        ConsentForm.load { form, loadError in
            Task { @MainActor in
                guard let form else {
                    if let error = loadError as NSError? {
                        logger.error("Consent form failed to load: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
                    }
                    finishGatheringConsent()
                    return
                }
                let window = ConsentFormWindow()
                form.present(from: window.presenter) { formError in
                    Task { @MainActor in
                        window.close()
                        if let error = formError as NSError? {
                            logger.error("Consent form failed: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
                        }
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

/// A transparent window above the app that exists only while the consent form is on screen. Sheets that close
/// underneath it (the scan screen) do not dismiss the form. It is created only when a form is about to be
/// presented, so it never blocks touches on the scan screen while the form loads or when no form is needed.
@MainActor
private final class ConsentFormWindow {
    private var window: UIWindow?
    private weak var previousKeyWindow: UIWindow?

    var presenter: UIViewController? { window?.rootViewController }

    init() {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else {
            return
        }
        previousKeyWindow = scene.windows.first(where: \.isKeyWindow)
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .normal + 1
        let root = UIViewController()
        root.view.backgroundColor = .clear
        window.rootViewController = root
        window.makeKeyAndVisible()
        self.window = window
    }

    func close() {
        window?.isHidden = true
        window = nil
        previousKeyWindow?.makeKey()
    }
}

/// Shows the shared banner. Only the active host takes the banner into its view, so the scan screen and the map
/// slot can both exist during the sheet transition without either one creating or discarding a banner.
private struct BannerHost: UIViewRepresentable {
    let bannerView: BannerView
    let isActive: Bool

    func makeUIView(context: Context) -> UIView {
        UIView()
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard isActive, bannerView.superview !== uiView else { return }
        bannerView.removeFromSuperview()
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        uiView.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: uiView.centerXAnchor),
            bannerView.centerYAnchor.constraint(equalTo: uiView.centerYAnchor)
        ])
    }
}

private final class BannerDelegate: NSObject, BannerViewDelegate {
    private weak var owner: ScanBannerAd?

    init(owner: ScanBannerAd) {
        self.owner = owner
    }

    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        AdsConfiguration.logger.notice("Banner loaded: \(bannerView.responseInfo?.loadedAdNetworkResponseInfo?.adNetworkClassName ?? "unknown", privacy: .public)")
        MainActor.assumeIsolated {
            owner?.receiveLoadResult(didLoad: true)
        }
    }

    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
        let error = error as NSError
        AdsConfiguration.logger.error("Banner failed: \(error.domain, privacy: .public) \(error.code, privacy: .public) \(error.localizedDescription, privacy: .public)")
        MainActor.assumeIsolated {
            owner?.receiveLoadResult(didLoad: false)
        }
    }

    func bannerViewDidRecordImpression(_ bannerView: BannerView) {
        AdsConfiguration.logger.notice("Banner impression recorded")
    }
}
