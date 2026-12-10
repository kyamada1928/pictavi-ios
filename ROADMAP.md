# ROADMAP

## MVP Goal

Deliver an iOS app where users can open their photo library as a map:

1. Grant photo access
2. Load geotagged photos
3. See photo thumbnails on a map
4. Move the map and see the bottom tray update
5. Tap a photo to view details

## MVP Status

Current status: MVP core is implemented.

Implemented:

- Photo access onboarding
- PhotoKit geotagged photo loading
- Fast mode with recent 1000 geotagged photos
- Optional full library scan
- Local metadata index
- Map annotations
- Annotation clustering
- Bottom tray
- Photo details
- Photo list
- Current location map movement
- Mock preview and UI debug menu

## Remaining MVP Hardening

1. Real-device QA with large photo libraries
2. Limited photo access UX verification
3. Full scan cancellation and resume behavior review
4. JSON index size/performance measurement
5. Privacy wording review
6. Basic unit tests for:
   - `LocationUtils`
   - `PhotoClusterService`
   - `PhotoIndexStore`
   - `PhotoLoadSettingsStore`

## Release Status

- `1.0 (2)`: approved and released, then distribution paused (reason 未確認)
- `1.0.1 (3)`: audit fixes (scan cancel, GPS changes, access changes, privacy link, backup exclusion, privacy manifest). Real-device QA and review pending. See `docs/GO_LIVE_WBS.md`.

## v1.1 Candidates

1. Reflect Photos library changes while running (`PHPhotoLibraryChangeObserver`)
2. Detail image failure / iCloud loading state with retry
3. Large library performance measurement and main-thread load reduction
4. Privacy wording refinement and policy link before permission
5. User-facing "delete saved index" setting
6. Build/test CI

## Planned For 1.1+ (2026-11-13, not started)

- English localization (iOS language; manual switch per DEC-20261113-001)
- Full scan ads (DEC-20261113-002; external setup AD-01..AD-10)
- Plan: `docs/FEATURE_PLAN_LOCALIZATION_AND_ADS.md`

## Post-MVP Improvement Candidates

1. Incremental photo index updates
2. SQLite or SwiftData based metadata index
3. Year/month filtering
4. Trip detection
5. Map cluster tuning by screen density
6. Cluster detail sheet
7. Ad SDK integration behind `ScanAdView`
8. More robust CI with build and test jobs
9. App Store privacy and permission copy polish
10. OpenClaw ChatOps expansion beyond PR-created notifications

## Explicitly Out Of Scope For Current MVP

- Login
- Server sync
- Cloud account
- Social sharing
- Subscription
- AI travel diary generation
- Android support
- Automatic merge/approve via bots

