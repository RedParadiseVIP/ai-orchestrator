# Decisions (ADR-lite)

## Principles (stable — do not change without a new ADR)

1. **Repo as source of truth**: All AI state lives in `/docs/ai-memory/`. No
   state in chat history.
2. **Single writer for memory**: Only Claude edits `active-task.md`,
   `worklog.md`, `decisions.md`, `LOCK.json`.
3. **Append-only inbox**: Codex and Gemini write new files to `_inbox/`, never
   overwrite memory files.
4. **Scope before execution**: Claude defines `Allowed paths` in
   `active-task.md` before Codex touches anything.
5. **Audit before merge**: Gemini reviews every non-trivial change before
   merging to main.
6. **Minimal CLAUDE.md**: Keep `CLAUDE.md` concise. Put situational workflows
   into Skills.
7. **Branch per task**: One Git branch per task ID. No direct commits to main.

---

## Active Decisions

### ADR-0001: Three-AI Orchestration Architecture

**Date:** 2026-03-30 **Status:** Accepted **Context:** Need to extend Claude's
working limits by delegating execution to Codex and auditing to Gemini, without
losing coherence across sessions. **Decision:** Adopt Claude (leader) → Codex
(executor) → Gemini (auditor) cycle with shared memory in repo.
**Consequences:**

- All context is durably stored in Git.
- Each AI has explicit roles and cannot overwrite others' zones.
- Requires discipline to update `active-task.md` and `LOCK.json` before each
  handoff. **Links:**
- Research report: `c:\Users\redpa\Downloads\deep-research-report.md`

---

## Superseded / Archived

_(Keep history; do not delete.)_
