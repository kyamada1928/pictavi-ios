# NEXT_TASK_PROPOSAL

Last updated: 2026-07-20

## Candidate 1: Upload And Resubmit Build 1.0 (2)

Goal:

- Upload PicTrail Build `1.0 (2)` and resubmit it to App Store Review after the Guideline 5.1.1(iv) rejection fix.

Why next:

- Internal TestFlight go-live, basic QA, privacy wording fixes, App Privacy, Privacy Policy URL, Support URL, App Store listing metadata, screenshots, age rating, and initial App Store Review submission are complete.
- Apple rejected Build `1.0 (1)` under Guideline 5.1.1(iv) because the custom photo permission pre-prompt button directly asked users to allow photo access.
- The local fix changes the pre-prompt button to the neutral label `続ける` and increments the build number to `1.0 (2)`.
- No additional implementation task is currently required.

Suggested scope:

- Upload/archive-submit Build `1.0 (2)` from Xcode or Transporter
- Select Build `1.0 (2)` in App Store Connect
- Add Review Notes if useful: photo permission pre-prompt button wording was changed to a neutral `続ける`
- Resubmit to App Store Review
- Monitor App Store Connect status, Apple emails, and Resolution Center
- If approved, confirm manual/automatic release method and run final pre-release check

Risk:

- Apple review may request additional metadata clarification, privacy clarification, or another new build.
- If a new SDK is added later, App Privacy / Privacy Policy / ATT must be rechecked.

## Candidate 2: Add Unit Tests For Core Pure Logic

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
