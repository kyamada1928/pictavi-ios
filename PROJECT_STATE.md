# PROJECT_STATE

Last updated: 2026-07-20

## Repository Overview

PicTrail is an iOS native SwiftUI app for viewing geotagged photos on a map.
The repository, Xcode project, target, and scheme names currently remain `MapAlbum` to avoid risky large-scale renames.
The user-visible app name is `PicTrail`.
The Bundle Identifier for TestFlight/App Store Connect is `com.kokiyamada.PicTrail`.
The product concept is:

> 地図で開く、あなたの写真フォルダ。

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
  - Uses a replaceable ad placeholder `ScanAdView`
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
- Current local version/build: `1.0 (2)`
- Rejection fix: completed locally by changing the photo permission pre-prompt button from `写真へのアクセスを許可する` to `続ける`
- Debug simulator build for `1.0 (2)`: passed
- Release simulator build for `1.0 (2)`: passed
- iOS Archive for `1.0 (2)`: passed at `build/PicTrail-ReviewFix-1.0.2.xcarchive`
- Archive metadata verified: display name `PicTrail`, Bundle Identifier `com.kokiyamada.PicTrail`, Version `1.0`, Build `2`
- Current phase: Build `1.0 (2)` upload / App Store Review resubmission preparation
- New implementation task: none currently required beyond the completed wording fix
- App Store production Go/No-Go is tracked separately as `PROD-001` in `docs/GO_LIVE_WBS.md`

Automated test suite:

- 未確認
- No dedicated unit/UI test target has been confirmed in the repository.

Lint command:

- 未確認
- No SwiftLint or formatter configuration has been confirmed in the repository.

## Known Issues And Constraints

- Full scan index is stored as JSON. This is simple and reviewable, but SQLite or SwiftData may be better for larger indexes.
- Full scan cache invalidation is basic. Deleted/changed assets are filtered when resolving `PHAsset`, but incremental update strategy is未確認.
- Clustering is geographic-grid based, not screen-distance based.
- No production ad SDK is integrated. `ScanAdView` is a placeholder only.
- No IAP / StoreKit implementation is integrated.
- The previous onboarding wording issue about current location has been corrected. The app now explains that current location is used to move the map near the user's current location and is not sent to a server.
- Initial TestFlight go-live is complete. App Store Review submission for `1.0 (1)` is complete, and Apple returned a Guideline 5.1.1(iv) rejection about custom photo permission pre-prompt button wording. Current work should prioritize uploading/resubmitting Build `1.0 (2)`, then monitoring review status, Resolution Center, crash/feedback, and release-method confirmation if approved.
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
- Remaining human tasks during Apple review include App Store Connect status checks, Apple email checks, Resolution Center checks, light TestFlight continued use, crash/feedback monitoring, release-method confirmation if approved, and response planning if rejected.
- App Store privacy wording and final permission copy were updated before submission.
- App Privacy is currently published as no data collected for v1.0 (1). Re-check App Privacy / Privacy Policy / ATT if an ad SDK, analytics SDK, IAP, or other third-party SDK is added later.
- Privacy Policy and Support pages are published on GitHub Pages.
- Launch screen visual details are provisional and require later design review.
- No new implementation task is currently planned; return to implementation only if Apple review, QA, or release preparation finds another bug or release-blocking issue.
