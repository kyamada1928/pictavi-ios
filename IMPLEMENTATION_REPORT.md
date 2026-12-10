# IMPLEMENTATION_REPORT

This file is the persistent implementation report log for Codex and other AI agents.
Append a new entry after each implementation task.

## Template

### YYYY-MM-DD - Short Task Name

#### Summary

- What changed:
- Why:

#### Scope

- In scope:
- Out of scope:

#### Changed Files

- `path/to/file`

#### Verification

Commands run:

```sh
# command
```

Results:

- Passed:
- Failed:
- Not run:

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- None

#### Notes

- None

## Entries

### 2026-06-24 - AI Development Workflow Bootstrap

#### Summary

- Added repository-level AI development operation templates.
- Added GitHub PR template.
- Added OpenClaw PR-created notification workflow and script.
- No app feature behavior was intentionally changed in this task.

#### Scope

- In scope:
  - Documentation and workflow files
  - OpenClaw notification scaffold
- Out of scope:
  - App feature changes
  - GitHub approve/merge automation
  - Telegram bot implementation inside this repository

#### Changed Files

- `AGENTS.md`
- `PROJECT_STATE.md`
- `ROADMAP.md`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`
- `docs/AI_DEV_WORKFLOW.md`
- `docs/OPENCLAW_CHATOPS.md`
- `.github/pull_request_template.md`
- `.github/workflows/pr-openclaw-notify.yml`
- `scripts/notify-openclaw-pr.ts`

#### Verification

Commands run:

```sh
npx --yes tsx scripts/notify-openclaw-pr.ts
```

The command was run without OpenClaw secrets to verify the safe skip path.

Results:

- Notification script safe-skip path: passed
- iOS Debug/Release build: not run for this documentation/workflow-only change

#### Discovered Requirements

- OpenClaw Gateway endpoint payload contract is未確認.

#### Needs Human Decision

- Decide who owns GitHub Secrets setup for `OPENCLAW_HOOK_URL` and `OPENCLAW_HOOK_TOKEN`.

#### Follow-up Issues

- Add CI build workflow separate from notification workflow.

### 2026-06-24 - OpenClaw Telegram Notification Step 1 Hardening

#### Summary

- Added practical OpenClaw/Telegram PR notification verification steps.
- Added a dedicated PR Telegram notification runbook.
- Added dry-run and diagnostic logging to the OpenClaw notification script.
- Kept GitHub approve/merge automation out of scope.
- No app feature behavior was changed.

#### Scope

- In scope:
  - Documentation for GitHub Secrets setup
  - Documentation for OpenClaw hook setup
  - Documentation for test PR verification
  - Notification script logging and dry-run mode
  - Implementation report and next task proposal updates
- Out of scope:
  - App feature changes
  - Telegram Bot implementation
  - OpenClaw Gateway implementation
  - GitHub approve/merge automation

#### Changed Files

- `docs/OPENCLAW_CHATOPS.md`
- `docs/PR_TELEGRAM_NOTIFICATION.md`
- `scripts/notify-openclaw-pr.ts`
- `.github/workflows/pr-openclaw-notify.yml`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `PROJECT_STATE.md`
- `docs/AI_DEV_WORKFLOW_IMPLEMENTATION_RESULT.md`

#### Verification

Commands run:

```sh
npx --yes tsx scripts/notify-openclaw-pr.ts
```

Result:

- Secrets未設定時のsafe skip: passed

Additional dry-run verification was performed with a local mock `pull_request` event payload.

Results:

- Dry-run payload preparation: passed
- OpenClaw POST skipped in dry-run: passed

#### Discovered Requirements

- OpenClaw Gateway endpoint schema remains未確認.
- Telegram routing settings remain未確認.

#### Needs Human Decision

- Confirm `OPENCLAW_HOOK_URL` and `OPENCLAW_HOOK_TOKEN` ownership.
- Confirm whether to add `reopened`, `synchronize`, `ready_for_review`, or `closed` PR notifications later.

#### Follow-up Issues

- Add CI Build Workflow remains the next recommended workflow task.

### 2026-06-28 - Map UI Polish from Device Screenshot

#### Summary

- Softened the photo cluster count badge color from strong red to a calmer teal.
- Removed the visible current-location text label and emphasized the circular location button instead.
- Removed the tray hint text that said photos can be tapped to move to the shooting location.

#### Scope

- In scope:
  - Map annotation cluster badge styling
  - Current-location floating button styling
  - Bottom photo tray copy cleanup
- Out of scope:
  - Photo loading logic
  - Map clustering behavior
  - Location permission flow

#### Changed Files

- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/Views/MapPhotoClusterView.swift`
- `MapAlbum/Views/CurrentLocationButtonView.swift`
- `MapAlbum/Views/PhotoTrayView.swift`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg "写真をタップすると撮影地点へ移動|Text\\(\"現在地\"\\)|showsLabel|\\.background\\(\\.red\\)" MapAlbum -n
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- Removed visible unwanted text and hard red badge usage: passed
- iOS Simulator Debug build: passed

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- Confirm final button emphasis and cluster badge color on a real device screenshot.

### 2026-06-28 - Launch Screen And Photo Navigation Tweaks

#### Summary

- Added a provisional SwiftUI launch screen shown briefly at app startup.
- Added quick top/bottom scroll controls to the photo list for larger photo sets.
- Added long-press navigation from bottom tray thumbnails to the photo detail screen.

#### Scope

- In scope:
  - App startup launch presentation
  - Photo list large-list navigation support
  - Bottom tray long-press detail interaction
- Out of scope:
  - Final launch screen visual design
  - Year/month filtering
  - Photo loading, clustering, and scan behavior

#### Changed Files

- `MapAlbum.xcodeproj/project.pbxproj`
- `MapAlbum/MapAlbumApp.swift`
- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Views/PhotoListView.swift`
- `MapAlbum/Views/PhotoTrayView.swift`
- `MapAlbum/Views/MapScreen.swift`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg "LaunchScreenView|PhotoListScrollTarget|onShowPhotoDetail|quickScrollThreshold" MapAlbum MapAlbum.xcodeproj/project.pbxproj -n
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- New launch screen file is registered in the Xcode project: passed
- Photo list quick-scroll and tray long-press symbols are present: passed
- iOS Simulator Debug build: passed

#### Discovered Requirements

- Final launch screen visual direction is not yet defined.
- Large photo list may later need year/month jump navigation, not only top/bottom movement.

#### Needs Human Decision

- Decide final launch screen design and display duration.
- Decide whether photo list navigation should group by year/month.

#### Follow-up Issues

- Validate long-press tray detail behavior on a real device.
- Validate photo list quick-scroll controls with large real photo libraries.

### 2026-06-28 - Bottom Tray Detail Popup

#### Summary

- Changed bottom tray long-press detail presentation from navigation push to a popup-style sheet.
- Kept map annotation tap detail navigation unchanged.
- The sheet supports medium and large detents with a visible drag indicator.

#### Scope

- In scope:
  - Bottom tray long-press detail presentation
- Out of scope:
  - Photo detail layout redesign
  - Annotation tap behavior changes
  - Photo loading or map behavior changes

#### Changed Files

- `MapAlbum/Views/MapScreen.swift`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- iOS Simulator Debug build: passed

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- Validate whether medium detent is tall enough for the photo detail content on real devices.

### 2026-06-28 - Photo List Middle Jump Control

#### Summary

- Added a middle jump button to the photo list quick-scroll controls.
- The new control scrolls to the photo around the center of the loaded photo list.
- Existing top and bottom jump controls remain unchanged.

#### Scope

- In scope:
  - Photo list navigation ergonomics
- Out of scope:
  - Year/month grouping
  - Filtering
  - Photo loading order changes

#### Changed Files

- `MapAlbum/Views/PhotoListView.swift`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- iOS Simulator Debug build: passed

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- Validate whether the center jump feels intuitive enough, or whether year/month jump navigation is needed.

### 2026-06-28 - Photo List Edge Scrubber

#### Summary

- Replaced photo list quick-jump buttons with a right-edge draggable scrubber bar.
- Dragging the bar moves to an approximate position in the loaded photo list.
- Added accessibility adjustable actions for incremental movement.

#### Scope

- In scope:
  - Photo list large-library navigation UI
- Out of scope:
  - Date grouping
  - Filtering
  - Scroll position synchronization while manually scrolling

#### Changed Files

- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/Views/PhotoListView.swift`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- iOS Simulator Debug build: passed

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- Validate whether the edge scrubber is discoverable enough on a real device.
- Consider adding a small date/count preview while scrubbing if users need more context.

### 2026-06-28 - Expand Tray Detail Sheet

#### Summary

- Changed the bottom tray long-press photo detail sheet from medium/large detents to large-only presentation.
- This makes the photo detail popup open with more vertical space by default.

#### Scope

- In scope:
  - Bottom tray long-press detail sheet height
- Out of scope:
  - Photo detail layout redesign
  - Annotation tap detail navigation

#### Changed Files

- `MapAlbum/Views/MapScreen.swift`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Results:

- iOS Simulator Debug build: passed

#### Discovered Requirements

- None

#### Needs Human Decision

- None

#### Follow-up Issues

- Validate on real devices whether large-only is preferable to an 80-90% custom detent.

### 2026-06-28 - GL-002 App Name Change To PicTrail

#### Summary

- Set the user-visible app display name to `PicTrail`.
- Updated launch screen, onboarding, and settings copy from `MapAlbum` to `PicTrail`.
- Documented the TestFlight / App Store Connect naming policy in `GO_LIVE_WBS.md`.
- Kept project, target, scheme, folder, Bundle Identifier, Team, and Signing settings unchanged to avoid risky large-scale renames.

#### Scope

- In scope:
  - Home screen display name
  - User-facing in-app name strings
  - Go-live WBS naming policy
- Out of scope:
  - Xcode project rename
  - Target rename
  - Scheme rename
  - Bundle Identifier change
  - Signing / Team changes

#### Changed Files

- `MapAlbum/Info.plist`
- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Views/OnboardingView.swift`
- `MapAlbum/Views/PhotoLoadModeSettingsView.swift`
- `docs/GO_LIVE_WBS.md`
- `docs/UI_INTERACTION_IMPROVEMENTS_SUMMARY.md`
- `PROJECT_STATE.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg "MapAlbum" MapAlbum/Views MapAlbum/Info.plist -n
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' DerivedData/Build/Products/Debug-iphonesimulator/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' DerivedData/Build/Products/Release-iphonesimulator/MapAlbum.app/Info.plist
```

Results:

- User-facing `MapAlbum` strings in `MapAlbum/Views` and `MapAlbum/Info.plist`: none found
- Debug simulator build: passed
- Release simulator build: passed
- Debug built app `CFBundleDisplayName`: `PicTrail`
- Release built app `CFBundleDisplayName`: `PicTrail`

#### Discovered Requirements

- App Store Connect app record must also be configured with the name `PicTrail`.

#### Needs Human Decision

- None

#### Follow-up Issues

- GL-035 app icon creation was completed in a later entry; Archive / App Store Connect visual validation remains required.

### 2026-06-28 - GL-035 PicTrail App Icon

#### Summary

- Created a PicTrail app icon for TestFlight readiness.
- Added a new `Assets.xcassets` catalog with an `AppIcon` set.
- Integrated the app icon asset catalog into the Xcode target resources.
- Configured the target build settings to use `AppIcon` as the compiled app icon.

#### Scope

- In scope:
  - AppIcon image generation
  - AppIcon asset catalog integration
  - Debug / Release build verification
- Out of scope:
  - Bundle Identifier changes
  - Xcode project / target / scheme rename
  - Team / Signing changes
  - App feature behavior changes
  - App Store Connect upload

#### Changed Files

- `MapAlbum.xcodeproj/project.pbxproj`
- `MapAlbum/Assets.xcassets/Contents.json`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/Contents.json`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-1024.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-20@2x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-20@3x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-29@2x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-29@3x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-40@2x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-40@3x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-60@2x.png`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-60@3x.png`
- `docs/GO_LIVE_WBS.md`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
find DerivedData/Build/Products/Debug-iphonesimulator/MapAlbum.app -maxdepth 1 -type f | sort | rg 'AppIcon|Assets.car|Info.plist'
```

Results:

- Debug simulator build: passed
- Release simulator build: passed
- Built Debug app contains `AppIcon60x60@2x.png` and `Assets.car`
- App icon PNGs are square, correctly sized, and have no alpha channel

#### Discovered Requirements

- Real-device home screen, Archive, and App Store Connect icon display still need visual confirmation during go-live QA.

#### Needs Human Decision

- Final brand icon direction can still be revisited before App Store production release.

#### Follow-up Issues

- Run an Archive dry run and confirm the AppIcon is accepted by Organizer / App Store Connect validation.

### 2026-06-28 - GL-003 To GL-006 Distribution Prep Check

#### Summary

- Checked current Bundle Identifier, version, build number, Team, Signing, and AppIcon build settings.
- Re-ran Release simulator build successfully.
- Created an iOS Archive successfully without changing signing, Bundle Identifier, project, target, or scheme names.
- Confirmed the Archive contains the PicTrail display name and compiled AppIcon assets.

#### Scope

- In scope:
  - GL-003 Bundle Identifier confirmation
  - GL-004 version / build number policy proposal
  - GL-005 Release build confirmation
  - GL-006 Archive creation check
- Out of scope:
  - App Store Connect upload
  - Export / notarized distribution package generation
  - Bundle Identifier changes
  - Team / Signing changes

#### Checked Values

- Bundle Identifier: `com.kokiyamada.MapAlbum`
- Display Name: `PicTrail`
- Marketing Version: `1.0`
- Build Number: `1`
- Development Team: `557T5YD66D`
- Signing Style: Automatic
- AppIcon build setting: `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS' -archivePath ./build/PicTrail-GL006.xcarchive -derivedDataPath ./DerivedData/ArchiveCheck archive
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' build/PicTrail-GL006.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' build/PicTrail-GL006.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleIcons' build/PicTrail-GL006.xcarchive/Products/Applications/MapAlbum.app/Info.plist
codesign -dv --verbose=4 build/PicTrail-GL006.xcarchive/Products/Applications/MapAlbum.app
```

Results:

- Release simulator build: passed
- iOS Archive creation: passed
- Archive display name: `PicTrail`
- Archive Bundle Identifier: `com.kokiyamada.MapAlbum`
- Archive version / build: `1.0 (1)`
- Archive contains `AppIcon60x60@2x.png` and `Assets.car`
- Archive AppIcon PNG is `120x120` with no alpha

#### Discovered Requirements

- The Archive was signed with `Apple Development`; TestFlight upload should use Organizer or export options to re-sign for App Store Connect distribution.
- Superseded by the later Bundle Identifier change: App Store Connect must use `com.kokiyamada.PicTrail`, not `com.kokiyamada.MapAlbum`.

#### Needs Human Decision

- Resolved by the later Bundle Identifier change to `com.kokiyamada.PicTrail`.

#### Follow-up Issues

- Create / confirm the App Store Connect app record.
- Run Organizer validation or `xcodebuild -exportArchive` with App Store Connect export options.

### 2026-06-28 - GL-003 Bundle Identifier Change To PicTrail

#### Summary

- Changed the app Bundle Identifier from `com.kokiyamada.MapAlbum` to `com.kokiyamada.PicTrail`.
- Kept the user-visible app name as `PicTrail`.
- Kept Xcode project, target, scheme, folder, Team, and Signing settings unchanged.
- Updated go-live documentation and project state to use the new Bundle Identifier.

#### Scope

- In scope:
  - `PRODUCT_BUNDLE_IDENTIFIER` for Debug / Release
  - Bundle Identifier references in go-live docs
  - Build and Archive verification
- Out of scope:
  - App Store Connect app record creation
  - Apple Developer App ID creation
  - Project / target / scheme rename
  - Team / Signing changes
  - App feature behavior changes

#### Changed Files

- `MapAlbum.xcodeproj/project.pbxproj`
- `docs/GO_LIVE_WBS.md`
- `IMPLEMENTATION_REPORT.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`

#### Verification

Commands run:

```sh
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS' -archivePath ./build/PicTrail-BundleIDCheck.xcarchive -derivedDataPath ./DerivedData/BundleIDArchiveCheck archive
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' build/PicTrail-BundleIDCheck.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' build/PicTrail-BundleIDCheck.xcarchive/Products/Applications/MapAlbum.app/Info.plist
```

Results:

- Debug simulator build: passed
- Release simulator build: passed
- iOS Archive creation: passed
- Archive display name: `PicTrail`
- Archive Bundle Identifier: `com.kokiyamada.PicTrail`
- Archive version / build: `1.0 (1)`
- Archive contains `AppIcon60x60@2x.png` and `Assets.car`
- Archive AppIcon PNG is `120x120` with no alpha

#### Discovered Requirements

- Apple Developer / App Store Connect must be configured for `com.kokiyamada.PicTrail`.
- Do not create the App Store Connect app record with `com.kokiyamada.MapAlbum`.
- The archive currently uses `Apple Development` signing. TestFlight upload still requires App Store Connect distribution export / validation.

#### Needs Human Decision

- None for the codebase. Apple Developer / App Store Connect registration must be performed by a human with account access.

#### Follow-up Issues

- Create the App ID / Bundle ID `com.kokiyamada.PicTrail` in Apple Developer if Automatic Signing does not create it.
- Create the App Store Connect app record using `com.kokiyamada.PicTrail`.

### 2026-07-09 - App Name And Bundle Identifier Change To PicTrail

#### Summary

- Changed the user-visible app name from `MemoryMap` to `PicTrail`.
- Changed the Bundle Identifier from `com.kokiyamada.MemoryMap` to `com.kokiyamada.PicTrail`.
- Kept Xcode project, target, scheme, folder, Team, and Signing settings unchanged.
- Reused the existing AppIcon artwork and renamed the asset filenames to `PicTrail-*`.
- Updated go-live, project state, next-task, decision, and follow-up documentation.

#### Scope

- In scope:
  - `PRODUCT_BUNDLE_IDENTIFIER`
  - `CFBundleDisplayName`
  - Launch screen, onboarding, and settings app-name strings
  - PicTrail AppIcon asset references
  - App Store Connect input values in documentation
- Out of scope:
  - Xcode project / target / scheme / folder rename
  - Team / Signing setting changes
  - AppIcon redesign
  - App Store Connect app record creation
  - App feature behavior changes

#### Changed Files

- `MapAlbum.xcodeproj/project.pbxproj`
- `MapAlbum/Info.plist`
- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Views/OnboardingView.swift`
- `MapAlbum/Views/PhotoLoadModeSettingsView.swift`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/Contents.json`
- `MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-*.png`
- `docs/GO_LIVE_WBS.md`
- `docs/UI_INTERACTION_IMPROVEMENTS_SUMMARY.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "MemoryMap|com\\.kokiyamada\\.MemoryMap" .
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/PicTrailDebug build
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/PicTrailRelease build
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS' -archivePath ./build/PicTrail-NameBundleCheck.xcarchive -derivedDataPath ./DerivedData/PicTrailArchive archive
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS' -archivePath ./build/PicTrail-UnsignedInspection.xcarchive -derivedDataPath ./DerivedData/PicTrailUnsignedArchive CODE_SIGNING_ALLOWED=NO archive
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' build/PicTrail-UnsignedInspection.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' build/PicTrail-UnsignedInspection.xcarchive/Products/Applications/MapAlbum.app/Info.plist
find build/PicTrail-UnsignedInspection.xcarchive/Products/Applications/MapAlbum.app -maxdepth 1 -type f | sort | rg 'AppIcon|Assets.car|Info.plist'
sips -g pixelWidth -g pixelHeight -g hasAlpha MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-1024.png MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-60@2x.png MapAlbum/Assets.xcassets/AppIcon.appiconset/PicTrail-AppIcon-60@3x.png
```

Results:

- Old name / Bundle Identifier search: no app code, build setting, active go-live planning, or user-facing docs references remain. Only intentional old/new migration references remain in this report and `DECISIONS.md`.
- Debug simulator build: passed.
- Release simulator build: passed.
- Signed iOS Archive: failed because no provisioning profile matching `com.kokiyamada.PicTrail` was available locally.
- Unsigned iOS Archive for metadata inspection: passed.
- Unsigned inspection Archive display name: `PicTrail`.
- Unsigned inspection Archive Bundle Identifier: `com.kokiyamada.PicTrail`.
- Unsigned inspection Archive contains `AppIcon60x60@2x.png` and `Assets.car`.
- Source AppIcon 1024 / 120 / 180 px PNGs are correctly sized and have no alpha.

#### Discovered Requirements

- Apple Developer needs an App ID / provisioning profile for `com.kokiyamada.PicTrail` before a signed iOS Archive can be created locally.
- App Store Connect app record should be created with:
  - App Name: `PicTrail`
  - Bundle ID: `com.kokiyamada.PicTrail`
  - SKU: `PICTRAIL-IOS-001`
  - Version: `1.0`

#### Needs Human Decision

- Primary Language for App Store Connect remains 未確認.

#### Follow-up Issues

- Create or refresh provisioning for `com.kokiyamada.PicTrail`.
- Rerun signed Archive and App Store Connect distribution export / validation.

### 2026-07-09 - Show PicTrail Icon On Startup Splash

#### Summary

- Updated the SwiftUI startup splash screen to show the PicTrail app icon and app name.
- Added a reusable `PicTrailLaunchLogo` image asset based on the existing AppIcon artwork.
- Removed the temporary SF Symbol `map.fill` mark from the splash screen.

#### Scope

- In scope:
  - Startup splash visual shown by `LaunchScreenView`
  - Asset catalog image for splash logo reuse
- Out of scope:
  - Native static LaunchScreen storyboard/plist changes
  - AppIcon redesign
  - App behavior changes after startup

#### Changed Files

- `MapAlbum/Views/LaunchScreenView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/Assets.xcassets/PicTrailLaunchLogo.imageset/Contents.json`
- `MapAlbum/Assets.xcassets/PicTrailLaunchLogo.imageset/PicTrailLaunchLogo.png`
- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/PicTrailLaunchLogoDebug build
xcrun assetutil --info DerivedData/PicTrailLaunchLogoDebug/Build/Products/Debug-iphonesimulator/MapAlbum.app/Assets.car | rg -n "PicTrailLaunchLogo|Name" -C 2
sips -g pixelWidth -g pixelHeight -g hasAlpha MapAlbum/Assets.xcassets/PicTrailLaunchLogo.imageset/PicTrailLaunchLogo.png
```

Results:

- Debug simulator build: passed.
- Built `Assets.car` contains `PicTrailLaunchLogo`.
- `PicTrailLaunchLogo.png` is `1024x1024` and has no alpha.

#### Discovered Requirements

- None.

#### Needs Human Decision

- Final launch screen visual direction remains tracked separately.

#### Follow-up Issues

- Validate the startup splash visually on real devices during go-live QA.

### 2026-07-12 - TestFlight Go-Live WBS Progress Update

#### Summary

- Updated the PicTrail TestFlight go-live WBS to match the current App Store Connect / TestFlight progress.
- Marked Release build, Archive, App Store Connect app creation, build upload, and TestFlight build processing as complete.
- Recorded the current blocker: TestFlight shows 「コンプライアンスがありません」 and Export Compliance is not answered.
- Split remaining work into human App Store Connect tasks and TestFlight real-device QA tasks.
- Confirmed that no new implementation task is planned unless TestFlight QA finds a bug or release-blocking issue.

#### Scope

- In scope:
  - WBS status cleanup
  - TestFlight next-action documentation
  - Project state and next task proposal updates
  - Follow-up issue status updates
  - Decision note refinement for the MemoryMap to PicTrail rename
- Out of scope:
  - Code changes
  - Xcode project / target / scheme / folder changes
  - Bundle Identifier changes
  - Team / Signing changes
  - App Store Connect operations

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "MemoryMap|com\\.kokiyamada\\.MemoryMap|コンプライアンス|Export Compliance|Internal Testing|What to Test|GL-007|ASC-004" .
rg -n 'DONE|TODO|コンプライアンスがありません|Build `1\.0 \(1\)`|新規実装' docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md IMPLEMENTATION_REPORT.md
```

Results:

- Documentation now records `PicTrail`, `com.kokiyamada.PicTrail`, and SKU `PICTRAIL-IOS-001` as current App Store Connect values.
- `MemoryMap` / `com.kokiyamada.MemoryMap` remain only as intentional migration history in `DECISIONS.md` and `IMPLEMENTATION_REPORT.md`.
- WBS marks GL-001, GL-002, GL-003, GL-004, GL-005, GL-006, GL-007, and GL-035 as DONE.
- WBS marks GL-008, GL-009, GL-010 through GL-034 as TODO.
- App Store Connect task table marks ASC-001 and ASC-002 as DONE, and ASC-003 through ASC-008 as TODO.
- No build, test, archive, or upload command was run because this was a documentation-only update.

#### Discovered Requirements

- At that time, the next human task was ASC-004 Export Compliance. This was superseded by the later TestFlight real-device QA update.
- At that time, Internal Testing group, What to Test, TestFlight install, and real-device QA remained incomplete. This was superseded by the later TestFlight real-device QA update.

#### Needs Human Decision

- Export Compliance answers were required from a human with App Store Connect access. This was completed later.
- App Privacy and Privacy Policy URL requirements remain human review items.

#### Follow-up Issues

- Superseded by `FUP-20260712-001 - Complete Remaining TestFlight QA And Go/No-Go Prep`.

### 2026-07-12 - Full Scan Monetization Phase Documentation

#### Summary

- Added a future `Full Scan Monetization / Ads / IAP Phase` to the local TestFlight go-live WBS.
- Documented that initial TestFlight does not include ad SDK or IAP and should prioritize full scan quality verification.
- Added MON-001 through MON-014 as later-phase tasks for ads, IAP, App Review, ATT, App Privacy, Privacy Policy, StoreKit, QA, and monetization Go/No-Go.
- Recorded that any paid one-time purchase must be positioned as ad removal, not scan acceleration.
- Recorded that photo originals and location data must not be passed to ad SDKs.

#### Scope

- In scope:
  - WBS / policy documentation
  - Future monetization task planning
  - Decision and follow-up tracking
- Out of scope:
  - Code changes
  - Ad SDK integration
  - StoreKit / IAP integration
  - Xcode settings changes
  - Bundle Identifier changes
  - Signing changes
  - App Store Connect operations

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "MON-|Full Scan Monetization|広告SDK|IAP|StoreKit|ATT|広告非表示|スキャン高速化|初回 TestFlight" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md DECISIONS.md FOLLOW_UP_ISSUES.md IMPLEMENTATION_REPORT.md
```

Results:

- WBS contains MON-001 through MON-014.
- Documentation states that ad SDK and IAP are not part of initial TestFlight.
- Documentation states that full scan monetization is a later phase and not an initial TestFlight blocker.
- Documentation states that paid one-time purchase, if adopted, is ad removal and not scan speedup.
- Documentation states that ad SDK adoption requires Apple review, ATT, App Privacy, Privacy Policy, and data collection review.
- No build, test, archive, upload, or App Store Connect operation was run because this was documentation-only.

#### Discovered Requirements

- Apple policy, IAP, ATT, App Privacy, Privacy Policy, and ad SDK data collection review are required before any monetization implementation.

#### Needs Human Decision

- Whether to use free ads, paid ad removal, both, or no monetization remains 未確認.

#### Follow-up Issues

- Continue with `FUP-20260712-002 - Plan Full Scan Monetization Phase`.

### 2026-07-12 - TestFlight Real-Device QA Result Update

#### Summary

- Reflected current TestFlight real-device QA results in the local go-live WBS and related documents.
- Marked Export Compliance, Internal Testing group setup, tester invite, TestFlight install, and basic iPhone QA as complete.
- Marked core launch/photo/map/tray/detail/photo-list/full-scan QA items as DONE.
- Kept local index, current location, device layout, large-photo, privacy, Info.plist wording, App Privacy, Privacy Policy, crash-log policy, known constraints, Go/No-Go, and feedback collection as remaining work.
- Marked Limited Photo Access wording as PARTIAL because the flow did not break, but wording review remains.

#### Scope

- In scope:
  - WBS status updates
  - QA result documentation
  - Project state update
  - Next task proposal update
  - Follow-up issue update
- Out of scope:
  - Code changes
  - Xcode settings changes
  - Bundle Identifier changes
  - Signing changes
  - App Store Connect setting changes

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "GL-010|GL-011|GL-012|GL-014|GL-015|GL-016|GL-017|GL-019|GL-024|GL-033|PARTIAL|Export Compliance|実機QA|Go/No-Go" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md IMPLEMENTATION_REPORT.md
```

Results:

- WBS records GL-010, GL-011, GL-012, GL-014, GL-015, GL-016, GL-017, GL-019, and GL-033 as DONE.
- WBS records GL-024 as PARTIAL.
- WBS keeps GL-013, GL-018, GL-020, GL-021, GL-022, GL-023, GL-025, GL-026, GL-027, GL-028, GL-030, GL-031, GL-032, and GL-034 as TODO.
- WBS records Export Compliance and Internal Testing group setup as DONE.
- No build, test, archive, upload, or App Store Connect operation was run because this was documentation-only.

#### Discovered Requirements

- What to Test input status still needs confirmation.
- Privacy/App Privacy/Privacy Policy and Go/No-Go work remain.

#### Needs Human Decision

- Go/No-Go decision remains pending.
- App Privacy and Privacy Policy URL decisions remain pending.

#### Follow-up Issues

- Continue with `FUP-20260712-001 - Complete Remaining TestFlight QA And Go/No-Go Prep` for remaining QA and Go/No-Go preparation.

### 2026-07-12 - Internal TestFlight Basic QA GO Update

#### Summary

- Reflected PicTrail v1.0 (1) internal TestFlight basic QA results in the WBS and related documents.
- Marked current location button QA as DONE because it does not crash in the basic real-device check.
- Recorded that no critical crash was reported in basic internal TestFlight QA.
- Recorded the Go/No-Go decision: internal TestFlight distribution is GO.
- Split Go/No-Go criteria between internal TestFlight GO and App Store production GO to avoid mixing current QA status with later release requirements.
- Kept App Store production release Go/No-Go as a separate future decision after privacy, App Privacy, Privacy Policy, known constraints, and feedback work.
- Kept Limited Photo Access wording as PARTIAL because the flow does not break, but wording review remains.

#### Scope

- In scope:
  - WBS status updates
  - Internal TestFlight QA result documentation
  - Internal TestFlight Go/No-Go decision recording
  - Project state, next-task, follow-up, and decision log updates
- Out of scope:
  - Code changes
  - Xcode settings changes
  - Bundle Identifier changes
  - Signing changes
  - App Store Connect setting changes
  - Build / archive / upload operations

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "GL-010|GL-011|GL-012|GL-014|GL-015|GL-016|GL-018|GL-024|GL-032|GL-033|内部TestFlight|critical crash|重大クラッシュ|GO|production Go/No-Go|本番公開" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
git diff --check -- docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
```

Results:

- WBS records GL-010, GL-011, GL-012, GL-014, GL-015, GL-016, GL-018, GL-032, and GL-033 as DONE.
- WBS records GL-024 as PARTIAL.
- WBS keeps GL-013, GL-020, GL-021, GL-022, GL-023, GL-025, GL-026, GL-027, GL-028, GL-030, GL-031, and GL-034 as TODO.
- Documentation records that internal TestFlight distribution is GO and that App Store production Go/No-Go remains separate.
- No build, test, archive, upload, or App Store Connect operation was run because this was documentation-only.

#### Discovered Requirements

- App Store production readiness still requires privacy wording, Info.plist permission wording, App Privacy, Privacy Policy, known constraints, feedback collection, and production Go/No-Go review.

#### Needs Human Decision

- App Store production Go/No-Go remains pending.
- App Privacy and Privacy Policy URL decisions remain pending.

#### Follow-up Issues

- Continue with `FUP-20260712-001 - Complete Production Readiness After Internal TestFlight GO`.

### 2026-07-14 - Go-Live WBS Production Readiness Refresh

#### Summary

- Updated `docs/GO_LIVE_WBS.md` to state that internal TestFlight go-live is complete for PicTrail v1.0 (1).
- Recorded the current phase as App Store production pre-release privacy / operations cleanup and additional QA.
- Renamed GL-032 to `内部TestFlight Go/No-Goレビュー` and kept it DONE.
- Added PROD-001 through PROD-006 for App Store production Go/No-Go, listing metadata, screenshots, age rating, review submission, and review-result response.
- Marked GL-009 / ASC-003 as PARTIAL because What to Test input status cannot be verified from local repository state.
- Marked GL-029 as PARTIAL because the ad SDK / ad stub policy is documented, while code confirmation and pre-production rejudgment remain.
- Updated project state, next-task proposal, follow-up issues, and decision log to separate completed internal TestFlight go-live from pending App Store production release.

#### Scope

- In scope:
  - WBS status cleanup
  - Production readiness task planning
  - Project state / next task / follow-up / decision documentation
- Out of scope:
  - Code changes
  - Xcode settings changes
  - Bundle Identifier changes
  - Team / Signing changes
  - App Store Connect setting changes
  - Build / archive / upload operations

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "内部TestFlight go-live|PROD-001|PROD-006|GL-032|ASC-003|GL-029|新規実装|App Store本番公開" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
git diff --check -- docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
```

Results:

- WBS records internal TestFlight go-live as complete and GO.
- WBS records the current phase as App Store production pre-release privacy / operations cleanup and additional QA.
- WBS includes PROD-001 through PROD-006 as TODO.
- GL-009 / ASC-003 remain PARTIAL pending App Store Connect confirmation.
- No build, test, archive, upload, or App Store Connect operation was run because this was a documentation-only update.

#### Discovered Requirements

- What to Test input status still requires App Store Connect confirmation.
- App Store listing information, screenshots, age rating, App Privacy, Privacy Policy, and production Go/No-Go remain before production release.

#### Needs Human Decision

- App Store production Go/No-Go remains 未確認.
- Full scan monetization / Ads / IAP before production release remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Complete Production Readiness After Internal TestFlight GO`.
- Continue `FUP-20260712-002 - Plan Full Scan Monetization Phase`.

### 2026-07-14 - What To Test And Local Index QA Completion Update

#### Summary

- Updated the go-live WBS to mark What to Test input as complete.
- Marked GL-009, ASC-003, and GL-013 as DONE.
- Recorded that after full scan, local index results are reused after app restart.
- Recorded that map/list views do not break after restart and that no critical crash was reported.
- Updated related project state, next task proposal, and follow-up issue text so the next phase focuses on privacy wording, Info.plist permission wording, App Privacy, Privacy Policy URL, and App Store listing information.

#### Scope

- In scope:
  - QA result documentation
  - WBS status updates
  - Project state / next task / follow-up documentation
- Out of scope:
  - Code changes
  - Xcode settings changes
  - Bundle Identifier changes
  - App Store Connect setting changes
  - Build / archive / upload operations

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "GL-009|GL-013|ASC-003|What to Test|ローカルインデックス|再起動|GL-025|GL-026|GL-027|ASC-005|GL-028|ASC-006|PROD-002" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md IMPLEMENTATION_REPORT.md
git diff --check -- docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md IMPLEMENTATION_REPORT.md
```

Results:

- WBS records GL-009, GL-013, and ASC-003 as DONE.
- Documentation records that What to Test is entered.
- Documentation records successful local index reuse after restart and stable map/list behavior after restart.
- No build, test, archive, upload, or App Store Connect operation was run because this was a documentation-only update.

#### Discovered Requirements

- Privacy wording, Info.plist permission wording, App Privacy, Privacy Policy URL, and App Store listing information are the next priority before production Go/No-Go.

#### Needs Human Decision

- App Store production Go/No-Go remains 未確認.
- Full scan monetization / Ads / IAP before production release remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Complete Production Readiness After Internal TestFlight GO`.

### 2026-07-14 - Privacy Review And App Privacy Draft

#### Summary

- Reviewed current privacy-related app strings and Info.plist usage descriptions for PicTrail v1.0 (1).
- Added `docs/PRIVACY_REVIEW.md` with current Info.plist strings, findings, suggested copy changes, App Privacy response draft, Privacy Policy draft, and future ad SDK/IAP recheck items.
- Documented that the current version has no ad SDK, no IAP / StoreKit, no login, no server sync, no cloud storage, and no photo upload based on current project context.
- Found one in-app wording issue: onboarding says current location is not acquired, but the app has a current-location button. A correction was proposed, but code was not changed.
- Marked GL-025, GL-026, GL-027 / ASC-005, and GL-028 / ASC-006 as PARTIAL in the WBS because drafts exist but human final decisions remain.
- Added open decisions for Privacy Policy public details and production privacy wording updates.

#### Scope

- In scope:
  - Privacy wording review
  - Info.plist usage description review
  - App Privacy response draft
  - Privacy Policy draft
  - WBS / project state / next task / follow-up / decision documentation
- Out of scope:
  - Code changes
  - Info.plist changes
  - Advertising SDK integration
  - IAP / StoreKit integration
  - Bundle Identifier changes
  - App Store Connect operations

#### Changed Files

- `docs/PRIVACY_REVIEW.md`
- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "NSPhotoLibraryUsageDescription|NSLocationWhenInUseUsageDescription|現在地は取得しません|広告SDK|IAP|StoreKit|App Privacy|Privacy Policy|GL-025|GL-026|ASC-005|ASC-006" MapAlbum docs/PRIVACY_REVIEW.md docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
git diff --check -- docs/PRIVACY_REVIEW.md docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md
```

Results:

- Current Info.plist permission strings were captured in `docs/PRIVACY_REVIEW.md`.
- The onboarding current-location wording issue is documented with suggested replacements.
- App Privacy and Privacy Policy drafts are documented.
- Future ad SDK / IAP recheck items are documented.
- No build, test, archive, upload, code edit, Info.plist edit, or App Store Connect operation was run.

#### Discovered Requirements

- Human must decide whether to apply onboarding and Info.plist wording changes before production.
- Human must confirm Privacy Policy developer name, inquiry contact, and public URL.
- Human must confirm final App Privacy answers against Apple definitions.

#### Needs Human Decision

- `DEC-20260714-002 - Privacy Policy Public Details`
- `DEC-20260714-003 - Privacy Wording Updates Before Production`
- App Store production Go/No-Go remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Complete Production Readiness After Internal TestFlight GO`.

### 2026-07-14 - Privacy Wording Fix Before Production

#### Summary

- Updated onboarding current-location wording so it no longer says current location is never acquired.
- Updated `NSPhotoLibraryUsageDescription` to state that photos and location information are processed on device and photo originals are not saved or sent.
- Updated `NSLocationWhenInUseUsageDescription` to state that current location is used to move the map near the user's current location and is not sent to a server.
- Updated privacy review and go-live docs to mark GL-025 and GL-026 as DONE.
- Kept App Privacy and Privacy Policy preparation as PARTIAL because Apple-definition confirmation, developer name, contact, and public URL still require human decisions.

#### Scope

- In scope:
  - Onboarding privacy wording
  - Info.plist photo/location usage descriptions
  - Privacy review / WBS / project state / next task / follow-up / decision documentation
- Out of scope:
  - New features
  - Advertising SDK integration
  - IAP / StoreKit integration
  - Bundle Identifier changes
  - Xcode project / target / scheme / folder rename
  - Team / Signing changes
  - App Store Connect operations

#### Changed Files

- `MapAlbum/Views/OnboardingView.swift`
- `MapAlbum/Info.plist`
- `docs/PRIVACY_REVIEW.md`
- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`

#### Verification

Commands run:

```sh
rg -n "現在地は取得しません" MapAlbum
plutil -p MapAlbum/Info.plist
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/PrivacyWordingDebug build
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/PrivacyWordingRelease build
/usr/libexec/PlistBuddy -c 'Print :NSPhotoLibraryUsageDescription' DerivedData/PrivacyWordingDebug/Build/Products/Debug-iphonesimulator/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :NSLocationWhenInUseUsageDescription' DerivedData/PrivacyWordingDebug/Build/Products/Debug-iphonesimulator/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :NSPhotoLibraryUsageDescription' DerivedData/PrivacyWordingRelease/Build/Products/Release-iphonesimulator/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :NSLocationWhenInUseUsageDescription' DerivedData/PrivacyWordingRelease/Build/Products/Release-iphonesimulator/MapAlbum.app/Info.plist
git diff --check -- MapAlbum/Views/OnboardingView.swift MapAlbum/Info.plist docs/PRIVACY_REVIEW.md docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md
```

Results:

- Old in-app wording `現在地は取得しません` was not found under `MapAlbum`.
- Source `Info.plist` contains the updated photo and location usage descriptions.
- Debug simulator build: passed.
- Release simulator build: passed.
- Built Debug and Release app Info.plist files contain the updated usage descriptions.

#### Discovered Requirements

- App Privacy final answers still require review against Apple's definitions.
- Privacy Policy developer name, inquiry contact, and public URL remain 未確認.

#### Needs Human Decision

- `DEC-20260714-002 - Privacy Policy Public Details`
- App Store production Go/No-Go remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Complete Production Readiness After Internal TestFlight GO`.

### 2026-07-15 - App Store Review Submission State Update

#### Summary

- Updated local WBS and related documentation to reflect that PicTrail v1.0 (1) has been submitted to App Store Review.
- Recorded Privacy Policy URL and Support URL published on GitHub Pages.
- Recorded App Privacy completion with `データの収集なし`.
- Marked App Privacy, Privacy Policy URL, App Store listing metadata, screenshots, age rating, and App Store Review submission as DONE.
- Moved current phase to Apple review waiting.
- Kept App Store production Go/No-Go as waiting/partial until Apple review result is known.
- Kept ads, IAP, and MON tasks as later-phase work and not blockers for the submitted v1.0 (1) build.

#### Scope

- In scope:
  - WBS progress update
  - Project state update
  - Next task / follow-up / decision documentation
  - Privacy review state update
- Out of scope:
  - Code changes
  - Xcode settings changes
  - Bundle Identifier changes
  - Team / Signing changes
  - App Store Connect operations
  - Advertising SDK integration
  - IAP / StoreKit integration

#### Changed Files

- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`
- `docs/PRIVACY_REVIEW.md`

#### Verification

Commands run:

```sh
rg -n "App Store Review|Apple審査|Privacy Policy URL|Support URL|データの収集なし|PROD-005|PROD-006|PROD-001|GL-027|ASC-005|GL-028|ASC-006|広告SDK|IAP|StoreKit" docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md docs/PRIVACY_REVIEW.md
git diff --check -- docs/GO_LIVE_WBS.md PROJECT_STATE.md NEXT_TASK_PROPOSAL.md FOLLOW_UP_ISSUES.md DECISIONS.md IMPLEMENTATION_REPORT.md docs/PRIVACY_REVIEW.md
```

Results:

- Documentation records PicTrail v1.0 (1) as submitted to App Store Review.
- Documentation records the current phase as Apple review waiting.
- WBS marks GL-027 / ASC-005, GL-028 / ASC-006, PROD-002, PROD-003, PROD-004, and PROD-005 as DONE.
- WBS leaves PROD-001 as waiting/partial and PROD-006 as waiting.
- No build, test, archive, upload, code edit, Xcode setting change, or App Store Connect operation was run.

#### Discovered Requirements

- During Apple review, monitor App Store Connect status, Apple emails, Resolution Center, TestFlight feedback, and crash reports.
- If approved, confirm release method and run final public-release check.
- If rejected, triage Resolution Center details and decide whether metadata, wording, or build changes are required.

#### Needs Human Decision

- App Store production Go/No-Go remains pending until Apple review result is known.
- Future monetization direction remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Monitor Apple Review After Submission`.

### 2026-07-20 - App Review 5.1.1(iv) Rejection Fix

#### Summary

- Addressed Apple Guideline 5.1.1(iv) feedback about the custom photo permission pre-prompt.
- Changed the photo permission pre-prompt button from `写真へのアクセスを許可する` to the neutral label `続ける`.
- Adjusted the onboarding explanation to state that PicTrail uses the photo library for geotagged map display, does not save/upload photo originals, and lets users choose the accessible photo range on the next iOS screen.
- Kept denied/restricted state guidance and existing app behavior unchanged.
- Incremented Build number from `1` to `2` while keeping Version `1.0`.
- Updated WBS and related documentation to record the rejection, local fix, and App Store Connect resubmission requirement.

#### Scope

- In scope:
  - `OnboardingView.swift` privacy pre-prompt wording
  - Build number update
  - Debug / Release / Archive verification
  - WBS / project state / next task / follow-up / decision / privacy review documentation
- Out of scope:
  - New features
  - Advertising SDK integration
  - IAP / StoreKit integration
  - Bundle Identifier changes
  - Xcode project / target / scheme / folder rename
  - Team / Signing changes
  - App Store Connect operations

#### Changed Files

- `MapAlbum/Views/OnboardingView.swift`
- `MapAlbum.xcodeproj/project.pbxproj`
- `docs/GO_LIVE_WBS.md`
- `PROJECT_STATE.md`
- `NEXT_TASK_PROPOSAL.md`
- `FOLLOW_UP_ISSUES.md`
- `DECISIONS.md`
- `IMPLEMENTATION_REPORT.md`
- `docs/PRIVACY_REVIEW.md`

#### Verification

Commands run:

```sh
rg -n "写真へのアクセスを許可する|CURRENT_PROJECT_VERSION|MARKETING_VERSION|PRODUCT_BUNDLE_IDENTIFIER|続ける|次の画面で" MapAlbum MapAlbum.xcodeproj/project.pbxproj
plutil -p MapAlbum/Info.plist
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/ReviewFixDebug build
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData/ReviewFixRelease build
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project MapAlbum.xcodeproj -scheme MapAlbum -configuration Release -destination 'generic/platform=iOS' -archivePath ./build/PicTrail-ReviewFix-1.0.2.xcarchive -derivedDataPath ./DerivedData/ReviewFixArchive archive
/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' build/PicTrail-ReviewFix-1.0.2.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' build/PicTrail-ReviewFix-1.0.2.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' build/PicTrail-ReviewFix-1.0.2.xcarchive/Products/Applications/MapAlbum.app/Info.plist
/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' build/PicTrail-ReviewFix-1.0.2.xcarchive/Products/Applications/MapAlbum.app/Info.plist
```

Results:

- App source no longer contains the old pre-permission button label `写真へのアクセスを許可する`.
- Source project settings now use `MARKETING_VERSION = 1.0`, `CURRENT_PROJECT_VERSION = 2`, and `PRODUCT_BUNDLE_IDENTIFIER = com.kokiyamada.PicTrail`.
- Source `Info.plist` remains valid and retains the final photo/location privacy usage descriptions.
- Debug simulator build: passed.
- Release simulator build: passed.
- iOS Archive: passed at `build/PicTrail-ReviewFix-1.0.2.xcarchive`.
- Archive metadata:
  - Display name: `PicTrail`
  - Bundle Identifier: `com.kokiyamada.PicTrail`
  - Version: `1.0`
  - Build: `2`

#### Discovered Requirements

- Human must upload/select Build `1.0 (2)` in App Store Connect and resubmit to App Review.
- Review Notes can mention that the photo permission pre-prompt button was changed to neutral wording.

#### Needs Human Decision

- App Store production Go/No-Go remains pending until the resubmitted build receives an Apple review result.
- Future monetization direction remains 未確認.

#### Follow-up Issues

- Continue `FUP-20260712-001 - Resubmit After App Review Rejection`.

### 2026-11-10 - 1.0.1 (3) Republication Fixes (Audit F01–F09)

#### Summary

- Phase 0: committed the App Store-approved `1.0 (2)` source as `a59fcf0` on branch `release/1.0.1` and tagged it `v1.0-build2`. Added `build/` and `*.xcarchive` to `.gitignore`. Identity with the shipped binary is inferred from file mtimes (no source newer than the 1.0 (2) archive), not proven.
- F01 / F09: full scan cancellation now reaches the detached worker (`CancellableWork.run`). A content generation ID discards stale scan results, progress, and loads. Index writes carry a token; cancel, restart, and access revocation invalidate pending writes. A deferred reload after cancel no longer invalidates a scan started right after it (found by a new test).
- F02: index records are reconciled with current PhotoKit location/date (`PhotoIndexReconciler`). GPS-removed or inaccessible photos are dropped and the saved index is updated.
- F03: photo access is re-checked when the app becomes active, and the Limited picker completion reloads photos. Denied/restricted access clears memory, thumbnail caches, and the saved index. A narrowed Limited selection prunes the index. Details of removed photos close.
- F04: Settings tab links to the privacy policy (URL returned HTTP 200).
- F05: index excluded from backups after every write and when a 1.0 index is loaded; file protection set explicitly.
- F06: location is requested only while the current location button is waiting.
- F07: `PrivacyInfo.xcprivacy` (UserDefaults, CA92.1) added to app resources.
- F08: `ScanAdView` shown only in Debug builds.
- Version: `1.0.1 (3)`. Bundle ID and display name unchanged.

#### Files

- `.gitignore`
- `MapAlbum/MapAlbumApp.swift`
- `MapAlbum/Models/PhotoIndexRecord.swift`
- `MapAlbum/Services/PhotoLibraryService.swift`
- `MapAlbum/Services/PhotoIndexStore.swift`
- `MapAlbum/Services/PhotoImageManager.swift`
- `MapAlbum/Services/LocationService.swift`
- `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- `MapAlbum/Views/MapScreen.swift`
- `MapAlbum/Views/FullScanProgressView.swift`
- `MapAlbum/Views/PhotoLoadModeSettingsView.swift`
- `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbum/PrivacyInfo.xcprivacy` (new)
- `MapAlbumTests/*.swift` (new, 4 files)
- `MapAlbum.xcodeproj/project.pbxproj`, `MapAlbum.xcodeproj/xcshareddata/xcschemes/MapAlbum.xcscheme`

#### Verification

- Debug simulator build: passed.
- Release simulator build: passed.
- Unit tests: 21 tests, 21 passed on iPhone 17 Simulator. Some runs failed before executing tests because the simulator refused to launch the host app ("Busy"); after `xcrun simctl shutdown all` two consecutive runs passed.
- iOS Archive: passed at `build/PicTrail-1.0.1-3.xcarchive`. Bundle ID `com.kokiyamada.PicTrail`, Version `1.0.1`, Build `3`, display name `PicTrail`, `PrivacyInfo.xcprivacy` present, no `[Perf]` / Debug menu / ad placeholder strings.
- Real-device QA: not done.

#### Risks

- PhotoKit / CoreLocation / scenePhase behavior is verified only with mocks and builds, not on devices.
- Photos library changes while running under full access are not reflected until the next load (v1.1).
- If a scan finishes saving before the cancel is processed, that completed index stays on disk (not shown in quick mode).
- Privacy policy text does not yet describe retention, deletion, or backup exclusion.

#### Needs Human Decision

- DEC-20261110-001 (re-release with 1.0.1), DEC-20261110-002 (data handling policy).

### 2026-11-10 - 1.0.1 Final Review Fixes

#### Summary

- Final diff review found two issues and fixed them minimally:
  - Access re-check ran on every inactive -> active transition (Notification Center, Control Center). Under Limited access this reloaded photos each time and cancelled a running full scan. Now it runs only after the app returned from the background (`handleScenePhaseChange`), and an unchanged Limited status no longer stops a running scan (the scan resolves against the current selection before saving).
  - `clearPhotoData()` called PhotoKit (`PHCachingImageManager`) at launch even before photo authorization, which could show the system prompt before the explanation screen. It now purges PhotoKit caches only if photos had been shown.
- Added 2 tests: `testOnlyReturningFromBackgroundRechecksAccess`, `testLimitedForegroundDuringScanKeepsScanAndSavesOnlySelectedPhotos`.

#### Files

- `MapAlbum/MapAlbumApp.swift`
- `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- `MapAlbumTests/PhotoMapViewModelTests.swift`

#### Verification

- Unit tests: 23 tests, 23 passed, two consecutive runs on iPhone 17 Simulator.
- Release build and Archive: see the commit's Archive verification in the 1.0.1 report.

#### Risks

- Whether the Limited picker or Settings round trip produces the expected scene phases is verified only by tests; real-device QA remains required.

### 2026-11-11 - Launch Loading Hang Investigation And Index Date Precision Fix

#### Summary

- Investigated the TestFlight `1.0.1 (3)` report that launch stays on 「写真を読み込んでいます」.
- Not reproduced on a dedicated simulator (PicTrail-Repro, iOS 27.2, synthetic geotagged photos only): fresh install Full and Limited via the real permission dialog (temporary XCUITest in a scratch copy), already-authorized quick mode (1,200 photos), and the real `v1.0 (2)` → `1.0.1 (3)` Release update with full-scan mode and a 26,205-record index.
- Static review: every `loadPhotos` path that returns early is superseded by `beginContentUpdate()`, which clears `isLoading`. No path that leaves `isLoading` true without a pending `await` was found.
- Found and fixed a real bug: the index stores ISO 8601 dates without fractional seconds, while PhotoKit dates keep them. `PhotoIndexReconciler` therefore treated almost every record as changed and the whole index was rewritten on every full-scan-mode launch (simulator: 1,202 of 1,205 records, only `lastIndexedAt` differed). Dates are now compared with a 1-second tolerance.
- This fix is not shown to be the cause of the hang.

#### Files

- `MapAlbum/Models/PhotoIndexRecord.swift`
- `MapAlbumTests/PhotoIndexReconcilerTests.swift` (`testIgnoresSubSecondDateDifferenceFromStoredIndex`)
- `MapAlbumTests/PhotoIndexStoreTests.swift` (`testReloadedIndexIsUnchangedAfterReconcilingWithPhotoKitDates`)
- Docs: `docs/GO_LIVE_WBS.md`, `NEXT_TASK_PROPOSAL.md`, `FOLLOW_UP_ISSUES.md`, `PROJECT_STATE.md`

#### Verification

- New tests failed before the fix (2 failures) and pass after.
- Full suite: 25 tests, 25 passed, two consecutive runs (PicTrail-Repro simulator).
- Debug and Release simulator builds succeeded.
- Simulator, 26,205-record index, two launches: the index file was not rewritten (mtime unchanged). loadRecords 0.24–0.60 s, resolve 1.33–1.34 s.

#### Risks

- Root cause of the real-device hang is unknown; Build 3 must not be used. Build 4 not created.
- Simulator synthetic photos are local, small, and not in iCloud; real libraries may behave differently.


### 2026-11-12 - Watchdog Crash Analysis (Build 3, iOS 27.2.1)

#### Summary

- With the user's approval, copied PicTrail crash logs from the test iPhone (read-only, `devicectl ... systemCrashLogs`): 5 × `0x8BADF00D` and 1 × `cpu_resource`. Symbolicated them with the uploaded archive's dSYM (`MapAlbum 2026-11-10, 21.24.xcarchive`, UUID `949159FD`, which matches the crashing binary). The `build/PicTrail-1.0.1-3-23000ad.xcarchive` UUID (`AE3CB23D`) is not the uploaded binary.
- Findings: the main thread keeps running SwiftUI `Map` updates (camera binding write-back, `MKMapView` configuration), 100% CPU for 90 s, memory 229 MB → 3.1 GB, thumbnail decoding on background threads. Root cause not identified.
- `1.0 (2)` was verified when the device ran iOS 26.5; iOS 27.2.1 was first seen on 2026-11-10, so a Build 3 regression is not established.
- Simulator (iOS 27.2) Time Profiler, Build 3 vs `1.0 (2)`, worldwide synthetic photos: no continuous update loop. Background snapshot hang 0.34–0.75 s (Build 3) vs 0.49 s (`1.0 (2)`).
- No app code changed in this step.

#### Next

- `NEXT_TASK_PROPOSAL.md` Candidate 1: device facts, then a `1.0 (2)` vs Build 3 A/B, then Instruments on device.

### 2026-11-12 - Map Camera Feedback Loop Fix (REPUB-037)

#### Summary

- Measured on the tester's iPhone (iOS 27.2.1, full access, quick mode), with approval:
  - Time Profiler over all processes for the TestFlight app (no install): severe hang of 38.9 s from launch. The main thread repeats `Map` update → `-[MKMapView _updateFramingUsingSetRegionBlock:]` → annotation add/remove → `onMapCameraChange` → `updateVisibleMapRect`.
  - Side-by-side diagnostic builds (`com.kokiyamada.PicTrail.diagb3` / `.diagv10` / `.diagfix`) log only counts and relative camera deltas.
- Root cause:
  - `updateInitialCameraIfNeeded()` was keyed on `visibleRegion == nil`. The map's first camera event arrives before the photos load, so the camera stayed `.automatic`.
  - With `.automatic`, the map re-frames itself to fit every annotation update, while the annotations are rebuilt from the visible region. On the device this alternated between two regions (span ratio 0.948 ↔ 1.055) about 250 times per second.
  - `1.0 (2)` behaves the same on the device, so this is not a Build 3 regression.
- Fix: `hasPositionedInitialCamera`, so the camera leaves `.automatic` once photos are loaded. Later loads still do not move the camera.

#### Files

- `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- `MapAlbumTests/PhotoMapViewModelTests.swift` (`testLoadedPhotosPositionCameraEvenIfMapReportedCameraFirst`, `testReloadDoesNotMoveCameraAgain`)

#### Verification

- The first new test fails without the fix.
- Full suite: 27 passed, two consecutive runs. Debug and Release simulator builds succeeded.
- Device, 40–50 s from launch:
  - B3 and v1.0: 9,950 and 9,200 loop cycles, CPU 140–167%, footprint growing to 1.5–1.6 GB.
  - Fix: 4 `MapScreen` body updates, 3 annotation updates, 70 thumbnail requests, CPU about 0% after launch, footprint 160–245 MB, no hang. It survived a background/foreground round trip.

#### Risks

- Why `1.0 (2)` worked on iOS 26.5 is not verified; it may depend on MapKit `.automatic` behavior or on the photo set.
- If the camera is set to `.automatic` elsewhere in future code, the loop could return.
- A Map position binding backed by `@Published` remains; no further change made.

### 2026-11-12 - 1.0.1 (4) Release Candidate

#### Summary

- Adopted the map camera loop fix and the index date-precision fix (human approval). Bumped `CURRENT_PROJECT_VERSION` to 4 (app target only).
- Committed on `release/1.0.1` and archived `1.0.1 (4)` from a clean `git archive` of that commit.

#### Files

- `MapAlbum.xcodeproj/project.pbxproj` (build 4)
- Code and tests from the two fixes; docs.

#### Verification

- 27 unit tests, Debug and Release builds, Archive verification: see the 2026-11-12 Build 4 report.

#### Risks

- Build 4 is not verified on a device via TestFlight yet. Re-release stays No-Go until QA, the privacy policy update, and Apple review.

### 2026-11-13 - Limited Picker Crash Fix And 1.0.1 (5)

#### Summary

- TestFlight `1.0.1 (4)` crash logs (2 × SIGABRT): `-[PHPhotoLibrary presentLimitedLibraryPickerFromViewController:completionHandler:]: unrecognized selector`, from 「選択写真を変更」 → `openLimitedPhotoPicker()`.
- Cause: PhotosUI.framework was not linked. `import PhotosUI` was used only for a category method, so the linker dropped it. `otool -L`: not linked in 1.0 (2), 3, or 4.
- Fix: link PhotosUI.framework explicitly in the app target (Frameworks build phase). Build number 5.
- Planned (not implemented): English support and full scan ads; see `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md`.

#### Files

- `MapAlbum.xcodeproj/project.pbxproj` (PhotosUI link, build 5, new test file)
- `MapAlbumTests/PhotoLibraryLinkageTests.swift`
- Docs: `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md` (new), `DECISIONS.md`, `ROADMAP.md`, `docs/GO_LIVE_WBS.md`, `NEXT_TASK_PROPOSAL.md`, `FOLLOW_UP_ISSUES.md`, `PROJECT_STATE.md`

#### Verification

- `PhotoLibraryLinkageTests` failed before the fix and passes after.
- 28 tests pass in two consecutive runs. Debug and Release builds link PhotosUI (Release binary, Debug `MapAlbum.debug.dylib`).

#### Risks

- The picker itself is verified only by the runtime selector check; it still needs a check on the device under Limited access.

### 2026-11-14 - 1.1 (2): Current Location At Launch, Policy Published

#### Summary

- The map moves near the current location once per launch when the map first appears, only if location access is already granted (`PhotoMapViewModel.moveToCurrentLocationOnLaunchIfAuthorized`). No prompt at launch, the map does not wait, failures keep the initial display silently. Skipped if the user moved the map (`positionedByUser`, cluster/tray/button) or the app went to the background first.
- `LocationService` serves several waiters with one `requestLocation()` (launch request and the button can overlap).
- `ITSAppUsesNonExemptEncryption = NO`; `ScanAdView` comment no longer says Japan-only. Build 2.
- Archive `PicTavi-1.1-2-25567cd` uploaded to App Store Connect (2026-11-14 12:40).
- pictrail-legal `main` `6089225` published: PicTavi 1.1 policy and support (ja/en), launch use of the current location.

#### Files

- `MapAlbum/Services/LocationService.swift`, `MapAlbum/ViewModels/PhotoMapViewModel.swift`, `MapAlbum/Views/MapScreen.swift`, `MapAlbum/Views/ScanAdView.swift`, `MapAlbum/Info.plist`, `MapAlbum.xcodeproj/project.pbxproj`, `scripts/verify_submission_build.sh`
- Docs: `docs/V1_1_DEVICE_QA_PROCEDURE.md` (5.5), `docs/V1_1_TEST_SUMMARY.md` (S18–S22), `docs/V1_1_LOCALIZATION_AND_ADS.md`, `PROJECT_STATE.md`

#### Verification

- 42 unit tests pass. `scripts/verify_submission_build.sh 25567cd`: 22/22 PASS.
- Simulator UI tests in a scratch copy: authorized, not determined, denied, failure, moved before the location arrived, tab switch, background, camera loop (S18–S22).

#### Risks

- Not verified on a device yet (TestFlight 1.1 (2)). No unit test for the launch move (LocationService wraps CLLocationManager directly).

### 2026-11-18 - 1.1.1 (1): Version Bump For App Store Screenshot Update

#### Summary

- Purpose: replace the App Store screenshots (already replaced in App Store Connect by the owner). No app behavior change.
- Branch `release/1.1.1` from `529818d` (feature/v1.1). App source (`MapAlbum`, `MapAlbum.xcodeproj`, `MapAlbumTests`) at `529818d` is identical to the 1.1 (2) build commit `25567cd`; only docs differ.
- Commit `72c6360`: `MARKETING_VERSION` 1.1 → 1.1.1, `CURRENT_PROJECT_VERSION` 2 → 1 (app target, Debug and Release). Build 1 was unused for 1.1.1 (no earlier 1.1.1 archive or ASC record known to Xcode).
- Archive `~/Library/Developer/Xcode/Archives/2026-11-18/PicTavi-1.1.1-1-72c6360.xcarchive` (clean `git archive` source, Release).
- Uploaded with `xcodebuild -exportArchive` (method `app-store-connect`, destination `upload`, automatic signing, `manageAppVersionAndBuildNumber=false`): 2026-11-18 01:15 JST `Upload succeeded`, "Uploaded package is processing".

#### Files

- `MapAlbum.xcodeproj/project.pbxproj` (version and build only)
- Docs: `IMPLEMENTATION_REPORT.md`, `PROJECT_STATE.md`, `NEXT_TASK_PROPOSAL.md`

#### Verification

- `scripts/verify_submission_build.sh 72c6360`: 22/22 PASS, version 1.1.1 (1).
- Archive Info.plist: `com.kokiyamada.PicTrail`, 1.1.1, build 1, display name PicTavi, production AdMob app ID, `ITSAppUsesNonExemptEncryption = false`.
- Upload warnings: no dSYM for GoogleMobileAds and UserMessagingPlatform (same as 1.1 (1)/(2); Google does not ship dSYMs).
- Unit tests were not re-run (no source change from 1.1 (2), where 42/42 passed).

#### Risks

- Build processing completion cannot be checked from here (no App Store Connect API key). Confirm in App Store Connect → TestFlight.
- Review submission is done by the owner; not done here.

### 2026-11-26 - Full Scan Banner Never Shown In 1.1.1 (fix/scan-ad-visibility)

#### Summary

- What changed: after a successful full scan the scan sheet stays up in a completed state (「スキャンが完了しました」, checked count, 「地図を見る」) instead of closing. Results are applied to the map at completion as before. `ScanAdView` keeps its place, so a banner still loading keeps loading. Each ad step is logged with `os.Logger` (category `Ads`): consent result, SDK start, request, loaded/failed (domain, code, message), impression. The QA build no longer holds the progress screen for 10 seconds.
- Why: in 1.1 – 1.1.1 the sheet was bound to `isFullScanInProgress` and closed when the scan finished (a few seconds), destroying the `BannerView` before consent check + SDK start + first load finished. The QA-only 10-second hold had hidden this.

#### Changed Files

- `MapAlbum/ViewModels/PhotoMapViewModel.swift` (`isShowingFullScanResult`, `dismissFullScanResult()`)
- `MapAlbum/MapAlbumApp.swift` (sheet binding, swipe-to-close only after completion)
- `MapAlbum/Views/FullScanProgressView.swift`, `MapAlbum/Views/UIDebugMenuView.swift`
- `MapAlbum/Views/ScanAdView.swift` (logging)
- `MapAlbum/Localizable.xcstrings` (3 strings, en)
- `MapAlbumTests/PhotoMapViewModelTests.swift` (2 tests)
- `scripts/build_qa_app.sh` (removed the 10-second hold)

#### Verification

- Unit tests: 44/44 pass (simulator iPhone 17).
- `scripts/verify_submission_build.sh HEAD`: all checks passed.
- iPhone 16, QA app `com.kokiyamada.PicTrail.v11qa`, no artificial delay:
  - Test unit: consent status 2 (not required), request → loaded in 1.5 s, impression recorded; owner saw the test banner.
  - Production App ID / unit `ca-app-pub-8159885307752022/2721263497` with this iPhone as test device (`2c96119ae66c0e711c622d6525638d11`): 2 scans, loaded in 1.8 s and 0.6 s, impressions recorded; owner saw the test banner both times. No load errors.

#### Risks

- Real (non-test) production fill is not verified (would be invalid traffic from a dev device). New apps can get `No fill` for a while; check the `Banner failed` log or AdMob reports after release.
- Version is still 1.1.1 (1); bump before archiving. Not uploaded or submitted.

### 2026-11-27 - Scan Banner Carried Into The Map Without A Forced Wait (1.1.2)

#### Summary

- Reverted `11e97b7` (「地図を見る」 locked until the banner had been on screen for 5 seconds): the user is never held.
- `ScanBannerAd` (shared, `@MainActor`) owns one `BannerView`. `beginScanSession()` runs when the scan sheet appears (once per scan): it requests only from idle or after a failure, never while loading or showing, so at most one request per scan start and no automatic retries.
- The same banner is shown on the scan screen (`ScanAdView`) and, after the sheet closes, in `MapAdSlotView` below the photo tray and above the tab bar (divider, 「広告」 label, 18pt above the tab bar). Only the active host attaches the banner, so closing the sheet neither discards nor re-requests it. The slot keeps its height while loading (nothing shifts under a finger) and disappears on failure, no fill, offline or no consent. The current location button moves up with the slot.
- Launches that only show the saved index start nothing (no slot, no ad traffic).
- Logs (`Ads` category): consent, SDK start, request, loaded, failed, impression, and paid event (value, currency, precision) as separate lines. Paid events need impression-level ad revenue turned on in AdMob (unverified).

#### Changed Files

- `MapAlbum/Views/ScanAdView.swift`, `MapAlbum/MapAlbumApp.swift`, `MapAlbum/Views/MapScreen.swift`, `MapAlbum/Utilities/DesignConstants.swift`
- `MapAlbumTests/AdsConfigurationTests.swift` (`ScanBannerAdTests`, 7 tests)
- Reverted from `11e97b7`: `ScanResultCloseGate`, its tests and strings, `DesignConstants.ScanAd` timings

#### Verification

- Unit tests: 51/51 pass (simulator iPhone 17).
- Simulator (Debug, sample unit; QA-only auto scan / auto close patch in a scratch copy): sheet closed 1 s after completion → banner finished loading afterwards and showed below the map; re-scan moved the shown banner into the sheet and back with no new request; saved-index launch: no `Ads` log, no slot; invalid unit → `Publisher data not found`, slot removed, map usable, one retry on the next scan only; `-PicTaviConsentGeography EEA` → consent form over the scan screen at scan start.
- iPhone 16, QA app (`scripts/build_qa_app.sh`, test unit, Release): launch sent nothing; scan → 「地図を見る」 right away → test banner below the map, no overlap with tray, tabs or location button (owner); background and return: banner kept (owner); re-scan normal (owner); log: 1 request, loaded in 1.5 s, impression, paid event `0 USD` (test ad), later loads are AdMob refreshes; airplane mode + relaunch + scan: no empty slot, everything usable (owner).

#### Risks

- Not verified: tapping the consent form buttons (EEA flow) on a device, real production fill, paid events with real ads, AdMob impression-level ad revenue setting.
- FUP-20261127-001 (scan error during the consent form), FUP-20261127-002 (Debug menu only).

#### Release (2026-11-27)

- Branch `release/1.1.2` from `release/1.1.1`, merged `fix/scan-ad-visibility` (`dcbbc60`), version `8ae9beb`: 1.1.2 (1). No 1.1.2 archive or App Store Connect build known to Xcode beforehand.
- Unit tests 51/51; `scripts/verify_submission_build.sh 8ae9beb`: all checks passed (production IDs, no test devices, no sample IDs, no QA bundle ID).
- Archive `~/Library/Developer/Xcode/Archives/2026-11-27/PicTavi-1.1.2-1-8ae9beb.xcarchive` (clean `git archive` source): `com.kokiyamada.PicTrail` 1.1.2 (1), production AdMob IDs, no test devices.
- Upload to App Store Connect: not done by the agent (tool permission denied). Owner: Xcode Organizer → this archive → Distribute App → App Store Connect → Upload.

### 2026-11-27 - Consent Form Outlives The Scan Sheet (FUP-20261127-001)

#### Summary

- What changed: The first-time UMP consent form is no longer presented from the scan sheet. `AdsConfiguration` checks `consentStatus == .required`, loads the form, and presents it from `ConsentFormWindow`, a transparent window (level normal + 1) created only right before presentation and closed in the form's completion handler (the previous key window is made key again). Where no form is needed, nothing changes and no window is created.
- Why: If the full scan failed while the form was up, the sheet closed and took the form with it; UMP could then never call back, `isGatheringConsent` stayed true and the map ad slot stayed reserved and empty for the rest of the process.

#### Scope

- In scope: consent form presentation for the scan banner.
- Out of scope: privacy options form in Settings (unchanged), FUP-20261127-002 (Debug only).

#### Changed Files

- `MapAlbum/Views/ScanAdView.swift`

#### Verification

Commands run:

```sh
xcodebuild test -project MapAlbum.xcodeproj -scheme MapAlbum -destination 'platform=iOS Simulator,name=iPhone 17'
# Simulator, Debug, a scratch copy with QA-only patches (forced scan failure after N s, auto scan start, JS click on the form button)
```

Results:

- Passed: 51/51 unit tests.
- Passed (simulator, EEA): scan fails while the form is up -> the scan sheet closes, the form stays over the map -> Consent -> `Consent gathered: status 3, canRequestAds true` -> SDK start -> banner loaded in the map slot -> impression -> paid event. Same with Do not consent (non-personalized request, loaded).
- Passed (simulator, EEA, normal scan): form over the scan screen -> Consent -> banner on the completed scan screen.
- Passed (simulator, Other): no form, banner loaded as before.
- Not run: on-device EEA check (needs a test device listed for UMP debug geography).

#### Discovered Requirements

- None
