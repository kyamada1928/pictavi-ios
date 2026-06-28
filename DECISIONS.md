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
- Context: Photo list now has top/bottom quick-scroll controls, but large libraries may need more precise navigation.
- Options:
  - Keep top/bottom quick-scroll only
  - Add year/month jump navigation
  - Add filters or grouped sections later
- Decision: 未確認
- Consequences: Navigation complexity and UI density depend on this choice.
- Follow-up: Validate current controls on large libraries and decide whether year/month grouping is needed.
