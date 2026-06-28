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
- Description: A provisional launch screen and photo list top/bottom quick-scroll controls are implemented, but final visual direction and large-library ergonomics need real-device validation.
- Suggested next step: Test on iPhone SE, standard iPhone, and Pro Max with a large photo library; decide whether to add year/month jump navigation.
- Related files:
  - `MapAlbum/Views/LaunchScreenView.swift`
  - `MapAlbum/Views/PhotoListView.swift`
  - `MapAlbum/Utilities/DesignConstants.swift`
- Needs human decision: Yes
