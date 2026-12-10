# NEXT_TASK_PROPOSAL

Last updated: 2026-11-26

## Candidate -1: TestFlight Check And Review Submission Of 1.1.2 (1) (owner)

1.1.2 (1) carries the scan banner from scan start into a slot below the map (`release/1.1.2`). See `IMPLEMENTATION_REPORT.md` 2026-11-27 for what to check in TestFlight. Then submit for review (owner). Before or after release:

- AdMob → Settings → Account: confirm impression-level ad revenue is on (otherwise no paid events).
- After release: AdMob reports (requests, match rate, impressions, estimated earnings). Do not repeatedly view or tap real ads on own devices.

## Candidate 0: Submit 1.1.1 (1) For Review (owner)

Status (2026-11-18): `PicTavi-1.1.1-1-72c6360` uploaded at 01:15 JST and processing. App is identical to 1.1 (2); only the App Store screenshots change.

1. App Store Connect → PicTavi → TestFlight → iOS: wait until build 1.1.1 (1) is no longer "Processing".
2. App Store tab → add version 1.1.1 if not yet created → Build → select 1.1.1 (1) → check screenshots and "What's New" → Add for Review / Submit.

## Candidate 1: Upload 1.0.1 (5) To TestFlight And Run Real-Device QA

Status (2026-11-12):

- `1.0.1 (5)` contains the map camera loop fix (REPUB-037), the PhotosUI link fix for the Limited picker crash (REPUB-039), the index date-precision fix, and F01–F09. Build 5 is a re-release candidate only.
- Builds 3 and 4 must not be distributed or submitted. Build 4 crashes on 「選択写真を変更」 under Limited access.

Human steps:

1. In Xcode Organizer, select `PicTrail-1.0.1-5-<commit>`, then Distribute App → App Store Connect → Upload (re-signs for distribution).
2. Install `1.0.1 (5)` from TestFlight on the iPhone that hung (iOS 27.2.1), keeping the existing TestFlight data.
3. Run the QA in Candidate 2, adding:
   - Launch: the spinner disappears and the map can be panned/zoomed within a few seconds.
   - Go to the home screen and come back several times: no crash (no new `0x8BADF00D` in Settings > Privacy & Security > Analytics Data).
   - Limited access: switch in Settings, then tap 「選択写真を変更」 (Settings tab) and 「選択を変更」 (map). The picker must open, and photos added or removed must be reflected.
   - A fresh install (delete only on a separate test device, or confirm with the owner first): the explanation screen appears before the system photo prompt.
4. Delete the diagnostic apps (PT Diag B3 / PT Diag v1.0 / PT Diag Fix) after QA.
5. Re-release Go only after QA, the privacy policy update (REPUB-031), and Apple review.

## Candidate 1b: Decide 1.1 Features (English, Full Scan Ads)

- Read `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md`, decide DEC-20261113-001 and DEC-20261113-002, then start on a feature branch after the 1.0.1 re-release.

## Candidate 2: Real-Device QA And Re-Release Of 1.0.1 (after REPUB-037)

Goal:

- Confirm on real devices that `1.0.1 (3)` fixes the 2026-11-10 audit findings, then submit it for review and decide re-release.

Why next:

- `1.0 (2)` was approved and released, then distribution was paused. The audit judged re-release of `1.0 (2)` as No-Go (HIGH F01–F04).
- `1.0.1 (3)` implements F01–F09 fixes, 23 unit tests pass, and the Archive is built. Real PhotoKit / CoreLocation behavior is not covered by automated tests.

Real-device QA (human, use a test device/library; do not share real photos or locations):

1. Full scan: start, cancel mid-scan, restart immediately. The sheet must close on cancel, the new scan must finish, and the result must match the second scan. Repeat cancel → cancel.
2. Full scan, then remove GPS from a photo and change another photo's location in the Photos app. Relaunch: the GPS-removed photo is gone, the moved photo is at its new location.
3. Limited access: in-app 「選択を変更」, add and remove photos. Changes appear without relaunch; a removed photo's detail screen closes.
4. Settings app: full → Limited, Limited selection change, → None (denied). Return to PicTrail each time. Denied shows onboarding and no photo data remains; re-allow and confirm the app recovers.
5. Current location: with location already allowed, relaunch and do NOT tap the button — no location indicator. Tap the button — map moves.
6. Settings tab → 「プライバシーポリシー」 opens the policy in Safari.
7. Full scan screen shows no ad placeholder in the Release/TestFlight build.
8. Layout on iPhone SE size, a standard iPhone, and an iPad (iPhone compatibility mode).
9. At least one full scan on a large library (record photo count, time, and whether the app stayed responsive).

Then (human):

- Update the public privacy policy (retention, deletion on access revocation, backup exclusion, Apple Maps vs developer server).
- Re-check App Privacy against `1.0.1`.
- Review/commit the `release/1.0.1` changes, upload `1.0.1 (3)`, submit for review.
- Decide re-release Go/No-Go after review approval and QA.

Risk:

- If the simulator-only verification missed OS behavior (e.g. scenePhase timing with the Limited picker), QA item 3/4 will show it.

## Candidate 2: Add Unit Tests For Core Pure Logic

Status note (2026-11-10): `MapAlbumTests` now exists with 23 tests for scan cancellation, index reconciliation/storage, and access changes. `LocationUtils` / `PhotoClusterService` tests remain.

Goal:

- Add test target and cover core logic.

Suggested tests:

- `LocationUtils`
- `PhotoClusterService`
- `PhotoLoadSettingsStore`
- `PhotoIndexStore` with temporary directory

Why next:

- The app now has map filtering, clustering, and indexing behavior that should be protected before UI changes continue.

Risk:

- Test target setup may require project file changes.

## Candidate 3: Full Scan Index Refresh Strategy

Goal:

- Define and implement a strategy for detecting stale local photo metadata.

Possible approaches:

- Manual rescan button
- Timestamp-based refresh recommendation
- PhotoKit change observer
- Incremental index update

Why next:

- Full scan cache exists, but long-term freshness behavior is未確認.

Risk:

- Product decision needed around automatic scans and user expectations.

## Candidate 4: Full Scan Monetization / Ads / IAP Phase

Goal:

- Decide whether and how to monetize full scan before App Store production release or in a later phase.

Suggested scope:

- Decide between free-with-ads, paid ad removal, or no ads
- Confirm Apple review, IAP, ATT, App Privacy, and Privacy Policy requirements
- Evaluate ad SDK data collection and ensure photo originals / location data are not passed to ad SDKs
- Design copy that clearly says paid purchase removes ads only and does not speed up scanning

Why later:

- Initial submitted build does not include ad SDK or IAP.
- Full scan quality, cancellation, progress, and large-library behavior should be validated before monetization decisions.
- Ads / IAP / MON tasks are not blockers for the submitted v1.0 (1) review.

Risk:

- Monetization can affect App Review, privacy disclosures, user trust, and release timing.

## Candidate 5: Finalize Launch And Large-List UX Polish

Goal:

- Refine the provisional launch screen and validate the photo list right-edge draggable scrubber on real devices.

Suggested scope:

- Decide final launch copy, icon treatment, and display duration
- Check iPhone SE / standard iPhone / Pro Max layouts
- Evaluate whether photo list also needs year/month jump navigation

Why next:

- The launch screen now shows the PicTrail icon and app name, and the photo list has a right-edge draggable scrubber, but the final visual direction and large-library navigation model are not yet decided.

Risk:

- Year/month jump navigation depends on product decisions around filtering and grouping.
