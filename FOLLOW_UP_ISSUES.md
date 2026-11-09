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

- Status: In Progress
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
