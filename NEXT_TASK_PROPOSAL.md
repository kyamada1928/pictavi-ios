# NEXT_TASK_PROPOSAL

Last updated: 2026-06-28

## Candidate 1: App Store Connect Record And Distribution Export

Goal:

- Prepare App Store Connect for `com.kokiyamada.MemoryMap` and validate a TestFlight-ready export/upload path.

Why next:

- GL-002 app naming, GL-035 app icon integration, Release build, and Archive creation are complete at the build level.
- The current Archive uses Apple Development signing, so the next go-live risk is App Store Connect registration and distribution signing/export.

Suggested scope:

- Confirm or create the Apple Developer App ID / Bundle ID for `com.kokiyamada.MemoryMap`
- Create the App Store Connect app record using `com.kokiyamada.MemoryMap`
- Export the Archive with App Store Connect distribution signing
- Run Organizer validation or an upload dry run
- Record any signing, bundle, privacy, or asset validation issues

Risk:

- App Store Connect setup may still be incomplete.
- Distribution export may require Apple Distribution certificate / provisioning setup beyond the current Apple Development archive.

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

## Candidate 4: Finalize Launch And Large-List UX Polish

Goal:

- Refine the provisional launch screen and validate photo list quick-scroll controls on real devices.

Suggested scope:

- Decide final launch copy, icon treatment, and display duration
- Check iPhone SE / standard iPhone / Pro Max layouts
- Evaluate whether photo list also needs year/month jump navigation

Why next:

- A simple launch screen and top/bottom jump controls now exist, but the final visual direction and large-library navigation model are not yet decided.

Risk:

- Year/month jump navigation depends on product decisions around filtering and grouping.
