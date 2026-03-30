# Codex → Gemini Audit Packet

## Header

- **Task ID:** `<TASK_ID>`
- **Branch:** `<BRANCH_NAME>`
- **From:** Codex (Executor)
- **To:** Gemini (Auditor)
- **Generated at:** `<ISO-8601>`
- **Commit/PR to audit:** `<COMMIT_SHA_OR_PR_URL>`

## Context

Audit the changes described below against the project's decisions and task
objectives. **Do NOT invent information outside the files referenced here.**

## Files to read (in order)

1. `docs/ai-memory/active-task.md` — defines the objective and acceptance
   criteria
2. `docs/ai-memory/decisions.md` — defines architectural principles and active
   decisions
3. `docs/ai-memory/_handoffs/<TASK_ID>/diff.patch` — the exact changes made
4. `docs/ai-memory/_handoffs/<TASK_ID>/checks.log` — test/linter output
5. `docs/ai-memory/_inbox/codex/<TASK_ID>-result.md` — Codex execution report

## Audit tasks

1. Verify the changes fulfill the stated objective without violating
   decisions/standards.
2. List risks: security, performance, maintainability, DX, regressions.
3. Classify findings as `must-fix` vs `should-fix` vs `nice-to-have`.
4. Ask for evidence (missing tests, edge cases) where needed.

## Required output format

Save your report to: `docs/ai-memory/_inbox/gemini/<TASK_ID>-audit.md`

```
## Summary
(5–10 lines)

## Must-Fix
- FILE:LINE — description

## Should-Fix
- FILE:LINE — description

## Questions
- ?

## Final Recommendation
APPROVE | REQUEST_CHANGES

## Machine-readable JSON
{ "task_id": "...", "recommendation": "...", "must_fix_count": 0, "files": [] }
```
