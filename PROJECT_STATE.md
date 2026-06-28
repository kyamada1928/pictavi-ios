# PROJECT_STATE

Last updated: 2026-06-28

## Repository Overview

MemoryMap is an iOS native SwiftUI app for viewing geotagged photos on a map.
The repository, Xcode project, target, and scheme names currently remain `MapAlbum` to avoid risky large-scale renames.
The user-visible app name is `MemoryMap`.
The Bundle Identifier for TestFlight/App Store Connect is `com.kokiyamada.MemoryMap`.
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

- Onboarding screen for photo library access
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
- Photo list quick scroll controls for large result sets
- Current location button for map movement
- SwiftUI launch screen shown at app startup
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

- Debug build: passed on 2026-06-28 with Bundle Identifier `com.kokiyamada.MemoryMap`
- Release build: passed on 2026-06-28 with Bundle Identifier `com.kokiyamada.MemoryMap`
- iOS Archive: passed on 2026-06-28 with Bundle Identifier `com.kokiyamada.MemoryMap`
- Archive signing observed: `Apple Development`; App Store Connect distribution export is still required for TestFlight upload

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
- OpenClaw endpoint contract is未確認. The notification script posts a conservative JSON payload.
- GitHub Actions secrets must be configured before PR notification works:
  - `OPENCLAW_HOOK_URL`
  - `OPENCLAW_HOOK_TOKEN`
- CI status at PR creation may be `pending` or `unknown`; final CI completion notification is not implemented.
- App Store privacy wording and final permission copy require human review.
- Launch screen visual details are provisional and require later design review.
