# FOLLOW_UP_ISSUES

Use this file for requirements, bugs, and improvement ideas discovered outside the active task.
Move items into GitHub Issues when they are ready for planning.

## Issue Template

### FUP-YYYYMMDD-001 - Title

- Status: Open | In Progress | Done | Dropped
- Source:
- Description:
- Suggested next step:
- Related files:
- Needs human decision: Yes | No

## Open Follow-up Issues

### FUP-20260624-001 - Add Dedicated PR Build CI

- Status: Open
- Source: AI development workflow bootstrap
- Description: This repository has local xcodebuild commands, but no dedicated build CI workflow has been confirmed.
- Suggested next step: Add `.github/workflows/ios-build.yml`.
- Related files:
  - `PROJECT_STATE.md`
  - `.github/workflows/pr-openclaw-notify.yml`
- Needs human decision: Yes

### FUP-20260624-002 - Confirm OpenClaw Gateway Contract

- Status: Open
- Source: OpenClaw notification scaffold
- Description: The notification script posts a conservative JSON payload, but the final OpenClaw Gateway schema is未確認.
- Suggested next step: Confirm endpoint contract and adapt `scripts/notify-openclaw-pr.ts`.
- Related files:
  - `docs/OPENCLAW_CHATOPS.md`
  - `scripts/notify-openclaw-pr.ts`
- Needs human decision: Yes

### FUP-20260624-003 - Add Tests For Index And Clustering

- Status: Open
- Source: Current project state review
- Description: Core logic exists for clustering and full scan indexing, but no test target has been confirmed.
- Suggested next step: Add unit test target for pure logic first.
- Related files:
  - `MapAlbum/Services/PhotoClusterService.swift`
  - `MapAlbum/Services/PhotoIndexStore.swift`
  - `MapAlbum/Utilities/LocationUtils.swift`
- Needs human decision: No

### FUP-20260628-001 - Validate Launch Screen And Large-List Controls

- Status: Open
- Source: Launch screen and photo navigation tweaks
- Description: A provisional launch screen and photo list right-edge draggable scrubber are implemented, but final visual direction and large-library ergonomics need real-device validation.
- Suggested next step: Test on iPhone SE, standard iPhone, and Pro Max with a large photo library; decide whether to add year/month jump navigation.
- Related files:
  - `MapAlbum/Views/LaunchScreenView.swift`
  - `MapAlbum/Views/PhotoListView.swift`
  - `MapAlbum/Utilities/DesignConstants.swift`
- Needs human decision: Yes

### FUP-20260709-001 - Create PicTrail Provisioning Profile

- Status: Done
- Source: PicTrail rename archive verification
- Description: Signed Archive and App Store Connect upload have since completed for `com.kokiyamada.PicTrail`.
- Suggested next step: No action remains for this issue.
- Related files:
  - `MapAlbum.xcodeproj/project.pbxproj`
  - `docs/GO_LIVE_WBS.md`
- Needs human decision: No

### FUP-20260712-001 - Resubmit After App Review Rejection

- Status: Done (`1.0 (2)` approved and released; see FUP-20261110-001 for the re-release track)
- Source: TestFlight go-live WBS update
- Description: Internal TestFlight go-live, basic QA, local index restart QA, privacy wording fixes, App Privacy, Privacy Policy URL, Support URL, App Store listing metadata, screenshots, age rating, and App Store Review submission are complete. PicTrail v1.0 (1) was rejected under Guideline 5.1.1(iv) because the custom photo permission pre-prompt button used direct permission wording. The local fix changes the button to `続ける` and prepares Build `1.0 (2)`.
- Suggested next step: Upload/select Build `1.0 (2)` in App Store Connect and resubmit. Then check App Store Connect status, Apple emails, Resolution Center, TestFlight feedback, and crash reports. If approved, confirm release method and run final public-release check.
- Related files:
  - `docs/GO_LIVE_WBS.md`
  - `MapAlbum/Views/OnboardingView.swift`
  - `MapAlbum.xcodeproj/project.pbxproj`
  - `NEXT_TASK_PROPOSAL.md`
- Needs human decision: Yes

### FUP-20260712-002 - Plan Full Scan Monetization Phase

- Status: Open
- Source: Full scan monetization WBS update
- Description: Future full scan monetization may include ads for free users and one-time paid ad removal, but submitted v1.0 (1) has no ad SDK and no IAP / StoreKit. Apple review, IAP, ATT, App Privacy, Privacy Policy, and ad SDK data collection need review before any future implementation.
- Suggested next step: In a later monetization phase, run MON-001 through MON-014 in `docs/GO_LIVE_WBS.md` and decide whether ads/IAP belong in a future release.
- Related files:
  - `docs/GO_LIVE_WBS.md`
  - `DECISIONS.md`
  - `PROJECT_STATE.md`
- Needs human decision: Yes

### FUP-20261110-001 - Re-Release 1.0.1 (3)

- Status: In Progress
- Source: 2026-11-10 republication audit and 1.0.1 fixes
- Description: `1.0.1 (3)` fixes F01–F09. Unit tests pass and the Archive is built. Real-device QA, privacy policy update, App Store review, and the human Go/No-Go are pending.
- Suggested next step: Run `NEXT_TASK_PROPOSAL.md` Candidate 1.
- Related files:
  - `docs/GO_LIVE_WBS.md`
  - `DECISIONS.md`
- Needs human decision: Yes

### FUP-20261111-001 - Launch Loading Hang On TestFlight 1.0.1 (3)

- Status: Fixed (2026-11-12; committed on `release/1.0.1`, included in `1.0.1 (4)`; TestFlight QA pending)
- Source: TestFlight report, 2026-11-11
- Description: On a real iPhone (iOS 27.2.1), `1.0.1 (3)` stays on 「写真を読み込んでいます」 at launch, and is killed by the watchdog (`0x8BADF00D`) after going to the background. Device logs show continuous SwiftUI `Map` updates on the main thread and memory growing to 3.1 GB (see REPUB-037). `1.0 (2)` was verified on iOS 26.5, not on 27.2.1. Not reproduced on the simulator (fresh install Full/Limited, v1.0 (2) → 1.0.1 update, 26,205-record full-scan index). A related bug was found and fixed: the whole index was rewritten on every launch because stored dates lack fractional seconds.
- Suggested next step: `NEXT_TASK_PROPOSAL.md` Candidate 1.
- Needs human decision: No (needs device logs)

### FUP-20261111-002 - Loading Failure Message And Retry (1.0.1 candidate)

- Status: Open
- Description: The loading overlay has no timeout, error state, or retry. Nothing fails today (PhotoKit calls return no errors), so a timeout needs a decision on what counts as failure. Decide after REPUB-037's cause is known.
- Needs human decision: Yes

### FUP-20261113-001 - Limited Picker Crash (PhotosUI Not Linked)

- Status: Fixed (2026-11-13; `1.0.1 (5)`; device check pending)
- Source: TestFlight `1.0.1 (4)` crash logs, 2026-11-12 23:56 / 23:57
- Description: Under Limited access, 「選択写真を変更」 crashed with `unrecognized selector presentLimitedLibraryPickerFromViewController:completionHandler:`. PhotosUI was not linked in any build since `1.0 (2)`, because only a category method was used. PhotosUI is now linked explicitly, with a regression test.
- Needs human decision: No

### FUP-20261127-001 - Scan Banner Stuck Loading If The Scan Fails During The Consent Form

- Status: Closed (2026-11-27, 1.1.2 (1) rebuild: the consent form is presented from its own window that outlives the scan sheet; verified on the simulator with a forced scan failure, EEA geography, Consent and Do not consent)
- Source: 1.1.2 scan banner rework (self review)
- Description: If a full scan fails (error, not completion) while the first-time UMP consent form is on screen, the scan sheet closes and takes the form with it. If UMP then never calls back, `AdsConfiguration` stays in "gathering consent" and the map ad slot keeps an empty, reserved space for the rest of the process. Needs an EEA/UK user, a first scan, and a scan error at the same time.
- Suggested next step: Present the consent form from a controller that outlives the sheet, or time out the wait and mark the banner unavailable.
- Related files:
  - `MapAlbum/Views/ScanAdView.swift`
- Needs human decision: No

### FUP-20261127-002 - Debug Menu Scan Screen Takes The Shared Banner (Debug only)

- Status: Open
- Source: 1.1.2 scan banner rework (self review)
- Description: The Debug-only UI menu shows `FullScanProgressView`; opening it after a scan in the same process moves the shared banner into it, and the map slot stays empty until the next scan. Release builds have no UI menu.
- Suggested next step: Give the debug sample its own placeholder instead of `ScanAdView`.
- Related files:
  - `MapAlbum/Views/UIDebugMenuView.swift`
- Needs human decision: No

### FUP-20261113-002 - English Support And Full Scan Ads (1.1+)

- Status: Planned
- Description: See `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md`, DEC-20261113-001, and DEC-20261113-002.
- Needs human decision: Yes

### FUP-20261110-002 - Reflect Photos Library Changes While Running (v1.1)

- Status: Open
- Source: Audit F03 / quality check
- Description: Under full access, photos added, deleted, or GPS-edited in the Photos app while PicTrail stays running are reflected only on the next load or relaunch. Deleted photos may show a placeholder thumbnail and the detail screen may keep loading.
- Suggested next step: Register a `PHPhotoLibraryChangeObserver` with debounced reload (skip while a full scan runs).
- Related files:
  - `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- Needs human decision: No

### FUP-20261110-003 - Detail Image Failure State (v1.1)

- Status: Open
- Source: Audit F10
- Description: `PhotoDetailView` keeps showing a spinner when PhotoKit returns no image (e.g. iCloud-only photo while offline).
- Suggested next step: Track loading/failed states and offer retry.
- Related files:
  - `MapAlbum/Views/PhotoDetailView.swift`
- Needs human decision: No

### FUP-20261110-004 - Large Library Performance Measurement (v1.1)

- Status: Open
- Source: Audit F11 / GL-023
- Description: Visible-photo filtering sorts all candidates on the main actor on every map move, and the full index is held in memory several times during load. Not measured on devices.
- Suggested next step: Measure on 10k / 100k photo libraries in Release, then decide on background filtering or top-K selection.
- Related files:
  - `MapAlbum/Utilities/LocationUtils.swift`
  - `MapAlbum/ViewModels/PhotoMapViewModel.swift`
- Needs human decision: Yes (acceptable thresholds)

### FUP-20261110-005 - Privacy Wording And Policy Access Before Permission (v1.1)

- Status: Open
- Source: Audit F13 / F04
- Description: `Info.plist` and onboarding say current location is used only on device; MapKit loads map data from Apple for the visible area. The privacy policy link is only in the Settings tab, which is reachable after photo access is granted.
- Suggested next step: Distinguish "not sent to the developer's server" from Apple map services, and consider a policy link on the onboarding screen.
- Related files:
  - `MapAlbum/Info.plist`
  - `MapAlbum/Views/OnboardingView.swift`
- Needs human decision: Yes (wording)
