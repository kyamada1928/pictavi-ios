# PROJECT_STATE

Last updated: 2026-11-27

## Repository Overview

PicTrail is an iOS native SwiftUI app for viewing geotagged photos on a map.
The repository, Xcode project, target, and scheme names currently remain `MapAlbum` to avoid risky large-scale renames.
The user-visible app name is `PicTrail`.
The Bundle Identifier for TestFlight/App Store Connect is `com.kokiyamada.PicTrail`.
The product concept is:

> 思い出を地図でふりかえる（1.1 / PicTavi から。旧: 地図で開く、あなたの写真フォルダ。）

The app processes photos and location metadata on device. There is no server login or cloud sync in the current implementation.

## Current Tech Stack

- iOS native app
- Swift
- SwiftUI
- PhotoKit
- MapKit
- PhotosUI
- iOS 17+
- Local JSON metadata cache for full photo scan index
- GitHub Actions workflow planned for PR notification

## Implemented App Features

- Onboarding screen for photo library access with neutral pre-permission button wording
- PhotoKit authorization handling:
  - `notDetermined`
  - `authorized`
  - `limited`
  - `denied`
  - `restricted`
- Limited photo access explanation and selected-photo picker entry point
- Photo access re-check when the app returns from the background (not on plain inactive -> active); Limited picker changes are reloaded; denied/restricted access clears in-memory photos and deletes the saved index (1.0.1)
- Fast photo loading mode:
  - UI label: `高速モード`
  - Loads recent geotagged photos up to `DesignConstants.Performance.photoFetchLimit`
  - Current limit: `1_000`
- Full library scan mode:
  - UI label: `全件スキャン`
  - Scans image assets across the photo library
  - Reports progress with `PhotoScanProgress`
  - Can be cancelled
  - Stores only metadata through `PhotoIndexStore`
  - Cancellation reaches the scan worker; cancelled, restarted, or access-revoked scans never save or show results (1.0.1)
  - Saved index is reconciled with current PhotoKit location/date on load (GPS-removed photos dropped) (1.0.1)
  - Saved index is excluded from device backups (1.0.1)
  - Full scan banner (`ScanAdView`, AdMob, UMP consent at the first scan): the only ad. Since `fix/scan-ad-visibility` (1.1.2): one shared banner (`ScanBannerAd`) is requested when a full scan starts and moves from the scan screen to a dedicated slot below the map (`MapAdSlotView`, between the photo tray and the tab bar) without being discarded or re-requested; 「地図を見る」 works right away. The slot keeps its space while loading and disappears on failure / no fill / offline / no consent. At most one request per scan start. Logs consent, SDK start, request, loaded/failed, impression, and paid event (estimated earnings) separately. No ad and no ad traffic when the map is only shown from the saved index (1.1+)
- Full scan monetization, ad SDK, and IAP are deferred to a later monetization phase unless `PROD-001` or `MON-014` explicitly decides to include them before App Store production release
- Local metadata index fields:
  - `assetLocalIdentifier`
  - `creationDate`
  - `latitude`
  - `longitude`
  - `mediaType`
  - `lastIndexedAt`
- Map display with SwiftUI `Map`
- Photo thumbnail annotations
- Geographic grid based photo clustering
- Cluster tap zoom
- Bottom photo tray for currently visible map range
- Bottom tray long-press detail navigation
- Photo detail screen with photo, date, coordinate, and small map
- Photo list tab
- Photo list right-edge draggable scrubber for large result sets
- Current location button for map movement
- (1.1.1 (1), release/1.1.1, 2026-11-18) Version bump only for the App Store screenshot update; app identical to 1.1 (2); uploaded to App Store Connect
- (1.1 (2), feature/v1.1) One-time move to the current location when the map first appears, only if location access is already granted; no permission prompt at launch, no waiting, skipped if the user moved the map or the app went to the background first
- SwiftUI launch screen shown at app startup with the PicTrail icon and app name
- Mock preview environment
- Debug-only UI menu
- Performance logging helpers

## Current Main Files

- App entry:
  - `MapAlbum/MapAlbumApp.swift`
- Models:
  - `MapAlbum/Models/PhotoAssetItem.swift`
  - `MapAlbum/Models/PhotoCluster.swift`
  - `MapAlbum/Models/MapAnnotationItem.swift`
  - `MapAlbum/Models/PhotoLoadMode.swift`
  - `MapAlbum/Models/PhotoScanProgress.swift`
  - `MapAlbum/Models/PhotoIndexRecord.swift`
- Services:
  - `MapAlbum/Services/PhotoLibraryService.swift`
  - `MapAlbum/Services/PhotoImageManager.swift`
  - `MapAlbum/Services/PhotoClusterService.swift`
  - `MapAlbum/Services/PhotoIndexStore.swift`
  - `MapAlbum/Services/PhotoLoadSettingsStore.swift`
  - `MapAlbum/Services/LocationService.swift`
- ViewModel:
  - `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- Views:
  - `MapAlbum/Views/OnboardingView.swift`
  - `MapAlbum/Views/MapScreen.swift`
  - `MapAlbum/Views/PhotoTrayView.swift`
  - `MapAlbum/Views/PhotoListView.swift`
  - `MapAlbum/Views/PhotoDetailView.swift`
  - `MapAlbum/Views/PhotoThumbnailView.swift`
  - `MapAlbum/Views/MapPhotoAnnotationView.swift`
  - `MapAlbum/Views/MapPhotoClusterView.swift`
  - `MapAlbum/Views/CurrentLocationButtonView.swift`
  - `MapAlbum/Views/FullScanProgressView.swift`
  - `MapAlbum/Views/ScanAdView.swift`
  - `MapAlbum/Views/PhotoLoadModeSettingsView.swift`
  - `MapAlbum/Views/LaunchScreenView.swift`
  - `MapAlbum/Views/UIDebugMenuView.swift`
- Privacy manifest:
  - `MapAlbum/PrivacyInfo.xcprivacy`
- Unit tests:
  - `MapAlbumTests/TestDoubles.swift`
  - `MapAlbumTests/PhotoMapViewModelTests.swift`
  - `MapAlbumTests/PhotoIndexStoreTests.swift`
  - `MapAlbumTests/PhotoIndexReconcilerTests.swift`

## Implemented AI Development Workflow Files

- `AGENTS.md`
- `PROJECT_STATE.md`
- `ROADMAP.md`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`
- `docs/AI_DEV_WORKFLOW.md`
- `docs/OPENCLAW_CHATOPS.md`
- `docs/PR_TELEGRAM_NOTIFICATION.md`
- `docs/AI_DEV_WORKFLOW_IMPLEMENTATION_RESULT.md`
- `.github/pull_request_template.md`
- `.github/workflows/pr-openclaw-notify.yml`
- `scripts/notify-openclaw-pr.ts`

## Build And Verification Commands

Known working commands:

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -project MapAlbum.xcodeproj \
  -scheme MapAlbum \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  build
```

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -project MapAlbum.xcodeproj \
  -scheme MapAlbum \
  -configuration Release \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath ./DerivedData \
  build
```

Current known result:

- Debug build: passed with Bundle Identifier `com.kokiyamada.PicTrail`
- Release build: passed with Bundle Identifier `com.kokiyamada.PicTrail`
- Archive: passed for Version / Build `1.0 (1)`
- App Store Connect app record: created
- App Store Connect build upload: completed
- TestFlight iOS build `1.0 (1)`: processed and visible in App Store Connect
- Export Compliance: completed
- Internal Testing group: created
- Internal tester: 1 tester added and invited
- TestFlight install on iPhone: completed
- Basic internal TestFlight QA: completed for launch, app name, photo access, map photo display, Limited Photo Access stability, map/tray behavior, photo detail, photo list right-edge scrubber, full scan start/progress/cancel, and current location button crash check
- TestFlight What to Test: entered in App Store Connect / TestFlight
- Local index QA: completed. After full scan, indexed results are reused after app restart, and map/list views do not break after restart.
- Critical crashes in basic internal TestFlight QA: none reported
- Internal TestFlight Go/No-Go: GO for Build `1.0 (1)`
- Internal TestFlight go-live: completed
- Privacy Policy URL: `https://kyamada1928.github.io/pictrail-legal/privacy.html`
- Support URL: `https://kyamada1928.github.io/pictrail-legal/support.html`
- App Privacy: completed and published as no data collected
- App Store listing metadata: completed
- App Store screenshots: completed
- Age rating: completed
- App Store Review submission: completed for `1.0 (1)`
- App Review result: Guideline 5.1.1(iv) rejection for non-neutral photo permission pre-prompt button wording
- `1.0 (2)`: approved by App Review and released on the App Store
- After release, distribution was paused by the developer. The pause reason and date are 未確認.
- `1.0 (2)` source baseline: tag `v1.0-build2` (commit `a59fcf0` on branch `release/1.0.1`). Identity with the shipped binary is inferred from file mtimes only.
- Republication audit (2026-11-10): HIGH 4 (F01–F04), MEDIUM 8, LOW 2. Report: `~/workplaces/_reports/PicTrail/20261110-003844-republication-audit.md`
- Current local version/build: `1.0.1 (3)` with F01–F09 fixes
- Rejection fix: completed locally by changing the photo permission pre-prompt button from `写真へのアクセスを許可する` to `続ける`
- Debug simulator build for `1.0 (2)`: passed
- Release simulator build for `1.0 (2)`: passed
- iOS Archive for `1.0 (2)`: passed at `build/PicTrail-ReviewFix-1.0.2.xcarchive`
- Archive metadata verified: display name `PicTrail`, Bundle Identifier `com.kokiyamada.PicTrail`, Version `1.0`, Build `2`
- `1.0.1 (3)` Debug / Release simulator builds: passed (2026-11-10)
- `1.0.1 (3)` iOS Archive: passed at `build/PicTrail-1.0.1-3.xcarchive` (Development-signed archive; distribution signing happens at export/upload)
- Archive verified: Bundle ID `com.kokiyamada.PicTrail`, Version `1.0.1`, Build `3`, display name `PicTrail`, `PrivacyInfo.xcprivacy` included, no Debug UI / perf log strings
- Current phase: `1.0.1 (3)` real-device QA pending, then privacy policy update, App Review submission, and human re-release Go/No-Go
- Re-release Go/No-Go: WAITING (not decided by fixes alone)
- App Store production Go/No-Go is tracked separately as `PROD-001` in `docs/GO_LIVE_WBS.md`

Automated test suite:

- `MapAlbumTests` unit test target (hosted in the app), 23 tests
- Command: `xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'platform=iOS Simulator,name=iPhone 17' test`
- 2026-11-10 result: 23/23 passed on iPhone 17 Simulator (some runs failed before executing tests because the simulator refused to launch the host app with "Busy"; rerun after `xcrun simctl shutdown all` passed)
- PhotoKit is abstracted behind `PhotoLibraryProviding`; tests use an in-memory mock. Real PhotoKit / CoreLocation behavior is not covered by automated tests.

Lint command:

- 未確認
- No SwiftLint or formatter configuration has been confirmed in the repository.

## Known Issues And Constraints

- Full scan index is stored as JSON. This is simple and reviewable, but SQLite or SwiftData may be better for larger indexes.
- Full scan index is reconciled with PhotoKit on load and on access changes. Photos added or deleted in the Photos app while PicTrail is running under full access are not reflected until the next load (no `PHPhotoLibraryChangeObserver`; v1.1 candidate).
- Clustering is geographic-grid based, not screen-distance based.
- 1.1 – 1.1.1 (published): the scan screen closed as soon as the scan finished (a few seconds), before the banner could load, so no ad was ever shown. Fixed on `fix/scan-ad-visibility` → 1.1.2 (banner carried into a slot below the map; test ads confirmed on device 2026-11-26/27). Real (non-test) production fill and paid events (needs impression-level ad revenue on in AdMob) are unverified.
- No IAP / StoreKit implementation is integrated.
- The previous onboarding wording issue about current location has been corrected. The app now explains that current location is used to move the map near the user's current location and is not sent to a server.
- `1.0 (1)` was rejected under Guideline 5.1.1(iv); `1.0 (2)` was approved and released, then distribution was paused. Current work is the `1.0.1 (3)` re-release track in `docs/GO_LIVE_WBS.md`.
- **2026-11-11: TestFlight `1.0.1 (3)` hung at launch and was killed by the watchdog on a real iPhone (iOS 27.2.1, REPUB-037). Build 3 must not be used for re-release.** Root cause (2026-11-12, confirmed on device): `Map` camera left at `.automatic` + annotations derived from the visible region = endless re-framing loop; also present in `1.0 (2)`. Fixed (`hasPositionedInitialCamera`), together with the index date-precision fix; both committed on `release/1.0.1` and archived as `1.0.1 (4)` (re-release candidate; TestFlight upload and QA pending). Unit tests: 27.
- **2026-11-13: TestFlight `1.0.1 (4)` crashed when opening the Limited picker (REPUB-039): PhotosUI.framework was not linked (since `1.0 (2)`). Fixed by linking it explicitly; `1.0.1 (5)` archived as the re-release candidate. Builds 3 and 4 must not be used.** Unit tests: 28. Planned for 1.1+: English support and full scan ads (`docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md`, not implemented).
- Future full scan monetization must be re-evaluated before App Store production release:
  - Free version may show ads in the full scan flow.
  - Paid one-time purchase, if adopted, should remove ads only and must not imply faster scanning.
  - Full scan duration still depends on photo count and device state.
  - Ad SDK / IAP adoption requires Apple review, App Privacy, Privacy Policy, ATT, and IAP requirement checks.
  - Photo originals and location data must not be passed to ad SDKs.
- OpenClaw endpoint contract is未確認. The notification script posts a conservative JSON payload.
- GitHub Actions secrets must be configured before PR notification works:
  - `OPENCLAW_HOOK_URL`
  - `OPENCLAW_HOOK_TOKEN`
- CI status at PR creation may be `pending` or `unknown`; final CI completion notification is not implemented.
- Remaining human tasks: real-device QA of `1.0.1 (3)`, privacy policy update (retention/deletion/backup exclusion), App Privacy re-check, App Store Connect upload and review, re-release Go/No-Go, and recording the distribution pause reason.
- App Store privacy wording and final permission copy were updated before submission.
- App Privacy is currently published as no data collected (recorded for v1.0; re-check for 1.0.1). Re-check App Privacy / Privacy Policy / ATT if an ad SDK, analytics SDK, IAP, or other third-party SDK is added later.
- Privacy Policy and Support pages are published on GitHub Pages.
- Launch screen visual details are provisional and require later design review.
- No new implementation task is currently planned; return to implementation only if Apple review, QA, or release preparation finds another bug or release-blocking issue.
