# DECISIONS

Use this file for decisions that require human judgment.
Do not silently decide product, privacy, monetization, or automation policy when the answer is uncertain.

## Decision Record Template

### DEC-YYYYMMDD-001 - Title

- Status: Proposed | Accepted | Rejected | Superseded
- Owner: 未確認
- Date:
- Context:
- Options:
- Decision:
- Consequences:
- Follow-up:

## Accepted Decisions

### DEC-20260709-001 - App Name And Bundle Identifier

- Status: Accepted
- Owner: Human
- Date: 2026-07-09
- Context: `MemoryMap` has trademark risk and must not be used. This decision was made before the App Store Connect app record was created.
- Options:
  - Keep the previous app name and Bundle Identifier
  - Rename the user-visible app to `PicTrail` and use `com.kokiyamada.PicTrail`
- Decision: Use `PicTrail` as the user-visible app name and `com.kokiyamada.PicTrail` as the Bundle Identifier. Keep Xcode project / target / scheme / folder names as `MapAlbum`.
- Consequences: Apple Developer and App Store Connect must be configured with the new Bundle Identifier and app name.
- Follow-up: App Store Connect app record, build upload, Export Compliance, internal testing setup, and internal TestFlight basic QA are complete.

### DEC-20260712-002 - Internal TestFlight Go/No-Go For PicTrail v1.0 (1)

- Status: Accepted
- Owner: Human
- Date: 2026-07-12
- Context: PicTrail v1.0 (1) was uploaded to TestFlight, Export Compliance was completed, internal testing was configured, the build was installed on an iPhone, and basic QA found no critical crash.
- Options:
  - GO for internal TestFlight distribution
  - NO-GO and return to implementation before continuing internal TestFlight
- Decision: GO for internal TestFlight distribution of PicTrail v1.0 (1).
- Consequences: No new implementation task is required at this point. App Store production release still requires separate privacy, App Privacy, Privacy Policy, known-constraints, feedback, and production Go/No-Go review.
- Follow-up: Continue the remaining WBS items for production readiness and return to implementation only if QA or feedback finds a release-blocking issue.

## Open Decisions

### DEC-20260624-001 - OpenClaw Gateway Payload Contract

- Status: Proposed
- Owner: 未確認
- Date: 2026-06-24
- Context: PR-created notification workflow posts a JSON payload to OpenClaw Gateway.
- Options:
  - Keep current generic payload shape
  - Align payload with a confirmed OpenClaw schema
  - Add versioned schema validation
- Decision: 未確認
- Consequences: Notification may need adjustment once OpenClaw endpoint contract is confirmed.
- Follow-up: Confirm expected hook URL, token format, and payload fields.

### DEC-20260624-002 - CI Requirements For PRs

- Status: Proposed
- Owner: 未確認
- Date: 2026-06-24
- Context: Build commands are known locally, but a dedicated GitHub CI build workflow is not yet configured.
- Options:
  - Debug simulator build only
  - Debug and Release simulator builds
  - Build plus test target after tests are added
- Decision: 未確認
- Consequences: PR notification CI status may be `unknown` until CI is added.
- Follow-up: Choose macOS runner and Xcode version.

### DEC-20260624-003 - Full Scan Index Storage Long-Term Direction

- Status: Proposed
- Owner: 未確認
- Date: 2026-06-24
- Context: Full scan metadata is currently stored as JSON.
- Options:
  - Keep JSON
  - Move to SQLite
  - Move to SwiftData
- Decision: 未確認
- Consequences: Large-library performance depends on this decision.
- Follow-up: Measure index size and load time on real devices.

### DEC-20260628-001 - Final Launch Screen Direction

- Status: Proposed
- Owner: 未確認
- Date: 2026-06-28
- Context: A provisional SwiftUI launch screen now appears briefly at app startup.
- Options:
  - Keep the current simple brand screen
  - Replace it with a more polished branded visual
  - Use only the native static launch screen and remove the SwiftUI splash
- Decision: 未確認
- Consequences: Startup feel and perceived loading behavior depend on this direction.
- Follow-up: Decide final copy, visual treatment, and display duration.

### DEC-20260628-002 - Photo List Large-Library Navigation Model

- Status: Proposed
- Owner: 未確認
- Date: 2026-06-28
- Context: Photo list now has a right-edge draggable scrubber, but large libraries may need more precise navigation.
- Options:
  - Keep the right-edge draggable scrubber only
  - Add year/month jump navigation
  - Add filters or grouped sections later
- Decision: 未確認
- Consequences: Navigation complexity and UI density depend on this choice.
- Follow-up: Validate current controls on large libraries and decide whether year/month grouping is needed.

### DEC-20260712-001 - Full Scan Monetization Direction

- Status: Proposed
- Owner: 未確認
- Date: 2026-07-12
- Context: Initial TestFlight should validate full scan quality without ad SDK or IAP. Future monetization may use ads for free users and a one-time paid ad removal option.
- Options:
  - Keep full scan with no ads or IAP
  - Show ads in the free full scan flow
  - Offer one-time paid ad removal for the full scan flow
  - Combine free ads with one-time paid ad removal
- Decision: 未確認
- Constraints:
  - Initial TestFlight does not include ad SDK or IAP.
  - Paid purchase must be framed as ad removal, not scan acceleration.
  - Full scan time depends on photo count and device state even for paid users.
  - Do not pass photo originals or location data to ad SDKs.
  - Confirm Apple review, IAP, ATT, App Privacy, and Privacy Policy requirements before implementation.
- Consequences: Monetization may affect App Review, privacy disclosures, release timing, and user trust.
- Follow-up: Run MON-001 through MON-014 in `docs/GO_LIVE_WBS.md` after initial TestFlight feedback or before App Store production release.

### DEC-20260714-001 - App Store Production Go/No-Go For PicTrail v1.0 (1)

- Status: Proposed
- Owner: Human
- Date: 2026-07-15
- Context: PicTrail v1.0 (1) completed internal TestFlight distribution, iPhone install, basic QA, privacy fixes, App Privacy, Privacy Policy URL, Support URL, App Store listing metadata, screenshots, age rating, and App Store Review submission. The app is currently waiting for Apple review.
- Options:
  - GO for App Store production release
  - NO-GO and return to QA / implementation
  - Defer production release until remaining privacy, metadata, or QA items are complete
- Decision: 未確認
- Consequences: Production release must not be treated as approved until Apple review result is known and `PROD-001` is completed.
- Follow-up: After Apple review result, decide whether to release, delay, or return to metadata/code changes.

### DEC-20260714-002 - Privacy Policy Public Details

- Status: Accepted
- Owner: Human
- Date: 2026-07-15
- Context: Privacy Policy and Support pages were published on GitHub Pages and registered in App Store Connect.
- Options:
  - Use the App Store seller/developer name and a dedicated support email
  - Use a personal developer name and personal contact email
  - Use another support/contact arrangement
- Decision: Use the published Privacy Policy URL `https://kyamada1928.github.io/pictrail-legal/privacy.html` and Support URL `https://kyamada1928.github.io/pictrail-legal/support.html` for v1.0 (1).
- Consequences: GL-028 / ASC-006 is complete for the submitted build. Future privacy-policy changes must be reflected on the published page and in App Store Connect if required.
- Follow-up: Recheck policy contents if ad SDK, analytics SDK, IAP, or other third-party SDK is added later.

### DEC-20260715-001 - App Privacy Answer For Submitted v1.0 (1)

- Status: Accepted
- Owner: Human
- Date: 2026-07-15
- Context: Submitted PicTrail v1.0 (1) has no ad SDK, no IAP / StoreKit, no login, no server sync, no cloud storage, no photo upload, and no external storage of photo originals. App Privacy was completed in App Store Connect.
- Options:
  - Answer as no data collected for the current build
  - Declare collected data despite local-only processing
  - Delay submission for additional privacy review
- Decision: App Privacy for v1.0 (1) is published as `データの収集なし`.
- Consequences: GL-027 / ASC-005 is complete for the submitted build. Any future ad SDK, analytics SDK, IAP, or third-party SDK may change this answer.
- Follow-up: Recheck App Privacy / Privacy Policy / ATT before adding ads, analytics, IAP, or third-party SDKs.

### DEC-20260715-002 - App Store Review Submission For PicTrail v1.0 (1)

- Status: Accepted
- Owner: Human
- Date: 2026-07-15
- Context: Privacy Policy URL, Support URL, App Privacy, age rating, App Store listing metadata, screenshots, and build selection were completed for PicTrail v1.0 (1).
- Options:
  - Submit PicTrail v1.0 (1) to App Review
  - Delay submission for more QA
  - Return to implementation before submission
- Decision: Submit PicTrail v1.0 (1) to App Store Review.
- Consequences: PROD-005 is complete. The project is now waiting for Apple review result.
- Follow-up: Monitor App Store Connect status, Apple emails, and Resolution Center.

### DEC-20260720-001 - Neutral Photo Permission Pre-Prompt Button

- Status: Accepted
- Owner: Human
- Date: 2026-07-20
- Context: Apple rejected PicTrail v1.0 (1) under Guideline 5.1.1(iv) because the custom screen shown before the photo library permission request used a button label that directly asked the user to allow photo access.
- Options:
  - Keep the direct button label and appeal
  - Change the pre-permission button to a neutral label such as `続ける` or `次へ`
  - Remove the custom pre-permission screen
- Decision: Change the pre-permission button label to the neutral label `続ける`, keep the explanatory copy factual, and increment the build number to `1.0 (2)` for resubmission.
- Consequences: The app behavior is unchanged except for the pre-permission wording. App Store Connect resubmission is required with Build `1.0 (2)`.
- Follow-up: Upload/select Build `1.0 (2)` in App Store Connect and resubmit to App Review.

### DEC-20260714-003 - Privacy Wording Updates Before Production

- Status: Accepted
- Owner: Human
- Date: 2026-07-14
- Context: Privacy review found that onboarding currently says `現在地は取得しません。`, while the app has a current-location button that requests current location to move the map. Info.plist wording is mostly aligned but has clearer proposed alternatives.
- Options:
  - Apply the proposed onboarding and Info.plist wording changes before production submission
  - Keep current Info.plist wording but update onboarding only
  - Defer wording changes and accept the review risk
- Decision: Apply the proposed onboarding and Info.plist wording changes before production submission.
- Consequences: GL-025 and GL-026 can be marked DONE after verification. App Privacy and Privacy Policy final confirmation remain separate tasks.
- Follow-up: Verify old current-location wording is removed, confirm Info.plist final strings, and run Debug / Release builds.

### DEC-20261110-001 - Re-Release PicTrail With 1.0.1 Instead Of 1.0 (2)

- Status: Proposed
- Owner: Human
- Date: 2026-11-10
- Context: `1.0 (2)` was approved and released on the App Store, then distribution was paused by the developer. The pause reason and date are 未確認. The 2026-11-10 republication audit found HIGH issues in `1.0 (2)`: full scan cancel still saved/showed results (F01), GPS removed in Photos was still shown from the saved index (F02), Limited/denied access changes were not reflected and the index was not deleted (F03), and no in-app privacy policy link (F04).
- Options:
  - Resume distribution of `1.0 (2)` as is (no review needed, but HIGH issues remain; no external data leak was found)
  - Submit `1.0.1 (3)` with F01–F09 fixes and resume distribution after review and real-device QA
- Decision: 未確認. Recommendation: submit `1.0.1 (3)`.
- Consequences: `1.0.1 (3)` requires real-device QA, a privacy policy update, App Store review, and a human Go/No-Go before distribution resumes.
- Follow-up: Record the distribution pause reason and date here when known.

### DEC-20261110-002 - Photo Data Handling On Access Changes And Scan Cancel (1.0.1)

- Status: Proposed
- Owner: Human
- Date: 2026-11-10
- Context: The audit required consistent data handling when photo access changes or a full scan is cancelled. 1.0.1 implements the behavior below; it should be confirmed as product policy and reflected in the privacy policy.
- Options:
  - Keep the implemented behavior
  - Keep the index on denial so a later re-grant does not require a rescan
- Decision: Implemented in 1.0.1, pending human confirmation:
  - Denied / restricted / not determined: in-memory photos and the saved index are deleted, load mode returns to quick mode.
  - Limited narrowed: index records outside the selection are deleted; accessible records are kept.
  - Full scan cancel: nothing from the cancelled scan is saved or shown; the app returns to quick mode. If the scan had already finished saving before the cancel was processed, that completed index stays on disk but is not used in quick mode.
  - Saved index is excluded from device backups.
- Consequences: Re-allowing access after denial requires a new full scan. The public privacy policy must describe retention and deletion.
- Follow-up: Update `https://kyamada1928.github.io/pictrail-legal/privacy.html` (REPUB-031).

### DEC-20261113-001 - Language Selection For English Support (1.1)

- Status: Proposed
- Context: The user wants English support, choosing Japanese or English automatically (suggested: from the IP address), plus a manual switch in Settings.
- Options:
  - IP-based country lookup: requires sending the IP address to an external service, conflicts with App Privacy "no data collected" and the privacy policy, and is wrong under VPN or while travelling. Not recommended.
  - Follow the iOS preferred language (standard, on-device). Recommended. The fallback for languages other than ja/en is English, or Japanese when the device region is JP.
  - Manual switch, option A: open the iOS per-app language setting (Apple-recommended, minimal code).
  - Manual switch, option B: an in-app language override (`.environment(\.locale)` + `String(localized:locale:)`). The permission prompts and some formats still follow the iOS language.
- Recommendation: iOS language + option A.
- Details: `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md` §1.
- Needs human decision: Yes

### DEC-20261113-002 - Full Scan Ads: Scope, Timing, And Tracking

- Status: Proposed (refines DEC-20260712-001)
- Context: The user wants ads during full scan and wants the application/preparation steps organized now.
- Decide:
  - Whether to adopt ads, and in which version (recommended: after the 1.0.1 re-release, separate from English if possible).
  - Network: AdMob recommended.
  - Format: one banner or native ad on the scan progress screen; no interstitial or rewarded ads.
  - Tracking: start with non-personalized ads only, without ATT.
  - Distribution outside Japan, which requires UMP consent for EEA/UK/CH.
  - Whether to add paid ad removal (IAP) later.
- Consequences: App Privacy changes from "no data collected". The privacy policy (JA/EN), `app-ads.txt` at the developer site root, AdMob account and tax setup, Info.plist SKAdNetwork entries, and review notes are all required.
- Constraints kept: no photos, locations, or photo metadata are passed to ad SDKs; ads are never a condition for scanning.
- Details: `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md` §2.
- Needs human decision: Yes
