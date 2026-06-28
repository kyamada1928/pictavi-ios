# AI Development Workflow

## Purpose

This document defines the shared workflow for ChatGPT, Codex, GitHub, and OpenClaw in this repository.
The same pattern is intended to be reused across future projects.

## Roles

### Human

- Defines product intent
- Approves product decisions
- Reviews PRs
- Merges code
- Owns secrets and external service configuration

### ChatGPT

- Helps shape requirements
- Reviews summaries and next task proposals
- Can prepare prompts or planning notes for Codex

### Codex

- Reads repository state
- Implements requested changes
- Runs verification
- Updates persistent project documents
- Leaves next task candidates

### GitHub

- Stores code review history
- Runs PR workflows
- Hosts PR templates and CI

### OpenClaw

- Receives PR-created hook payloads
- Routes notification text to Telegram
- Does not approve or merge PRs in the current setup

## Standard Task Flow

1. Human creates a request.
2. Codex reads:
   - `AGENTS.md`
   - `PROJECT_STATE.md`
   - `ROADMAP.md`
   - `DECISIONS.md`
   - `FOLLOW_UP_ISSUES.md`
3. Codex scopes the change.
4. Codex edits only relevant files.
5. Codex runs relevant verification.
6. Codex updates persistent docs:
   - `IMPLEMENTATION_REPORT.md`
   - `PROJECT_STATE.md` if state changed
   - `NEXT_TASK_PROPOSAL.md` if next steps changed
   - `DECISIONS.md` for human decisions
   - `FOLLOW_UP_ISSUES.md` for discovered issues
7. Human opens PR.
8. GitHub Actions posts a PR-created notification to OpenClaw.
9. OpenClaw forwards a compact Telegram notification.
10. Human reviews and merges manually.

## Required Codex Report Format

Every non-trivial task should end with:

- Changed files
- Implemented behavior
- Verification commands and results
- Known constraints
- Next task candidates

## Privacy Rules

Do not send any of the following to OpenClaw, Telegram, or other external tools:

- Full source diff
- Secrets
- User photos
- User location metadata
- Personal photo library details
- Signing credentials

PR notification payloads may include:

- Repository
- PR number
- PR title
- PR URL
- Author
- Base branch
- Head branch
- Changed file count
- Current CI status summary

## Human Decision Rules

Use `DECISIONS.md` when any of these are unclear:

- Product policy
- Privacy policy
- Monetization
- External services
- Automation that can affect merge/approval/release
- App Store wording
- Data retention

## Follow-up Issue Rules

Use `FOLLOW_UP_ISSUES.md` for:

- Bugs found outside the current scope
- Missing tests
- Future refactors
- Workflow gaps
- Requirements discovered during implementation

