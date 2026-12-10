# AGENTS.md

## Purpose

This repository uses ChatGPT, Codex, GitHub, and OpenClaw as a semi-automated development workflow.
Agents working in this repository must preserve project context, leave implementation reports, and prepare clear next actions for humans and future agents.

## Permanent Rules For Codex

1. Read these files before starting non-trivial work:
   - `AGENTS.md`
   - `PROJECT_STATE.md`
   - `ROADMAP.md`
   - `DECISIONS.md`
   - `FOLLOW_UP_ISSUES.md`
2. Do not change app behavior when the user asks only for documentation, workflow, or operation changes.
3. Do not finalize uncertain product decisions by inference. Write `未確認` or add an item to `DECISIONS.md`.
4. Keep privacy constraints intact:
   - Do not send photos, location data, full diffs, secrets, or personal data to external services.
   - Store only metadata required for map display unless the user explicitly approves another design.
5. After implementing code, update or append:
   - `PROJECT_STATE.md` when repository state changes
   - `IMPLEMENTATION_REPORT.md` with summary, files, verification, and risks
   - `NEXT_TASK_PROPOSAL.md` with current next task candidates
   - `FOLLOW_UP_ISSUES.md` for discovered requirements outside the current scope
   - `DECISIONS.md` for unresolved human decisions
6. Always report:
   - Changed files
   - Implemented behavior
   - Verification commands and results
   - Known constraints
   - Suggested next actions
7. Prefer small, reviewable changes. Avoid unrelated refactors.
8. Do not approve, merge, or auto-close GitHub PRs. Human review remains required.
9. OpenClaw integration in this repository is notification-only unless humans explicitly approve more automation.

## Expected End-Of-Task Checklist

- [ ] Existing app behavior preserved unless requested
- [ ] Build/test/lint commands run when relevant
- [ ] `IMPLEMENTATION_REPORT.md` updated
- [ ] `PROJECT_STATE.md` updated if capabilities changed
- [ ] `NEXT_TASK_PROPOSAL.md` updated if next steps changed
- [ ] Human decisions recorded in `DECISIONS.md`
- [ ] Follow-up issues recorded in `FOLLOW_UP_ISSUES.md`

