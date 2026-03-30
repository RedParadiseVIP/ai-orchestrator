# Claude → Codex Handoff Packet

## Header

- **Task ID:** `<TASK_ID>`
- **Branch:** `<BRANCH_NAME>`
- **From:** Claude (Leader)
- **To:** Codex (Executor)
- **Generated at:** `<ISO-8601>`
- **Commit at time of handoff:** `<COMMIT_SHA>`

## Mission

_(One paragraph: what Codex must implement. Be specific and bounded.)_

## Required reading (in order)

1. `docs/ai-memory/active-task.md`
2. `docs/ai-memory/decisions.md`
3. `docs/ai-memory/worklog.md`
4. `docs/ai-memory/_handoffs/<TASK_ID>/claude_to_codex.md` ← this file

## Allowed paths (STRICT — do not touch anything else)

```
<path/to/file-or-glob>
<path/to/file-or-glob>
```

## Forbidden paths (always — even if it seems logical to change them)

```
docs/ai-memory/active-task.md
docs/ai-memory/worklog.md
docs/ai-memory/decisions.md
docs/ai-memory/LOCK.json
CLAUDE.md
AGENTS.md
```

## Steps to execute

1. _(step 1)_
2. _(step 2)_
3. _(step 3)_

## Required checks before finishing

```bash
# Replace with project-specific commands:
# npm test
# python -m pytest
# npm run lint
echo "TODO: run project tests/linters"
```

## Output requirements

Write your execution report to:
`docs/ai-memory/_inbox/codex/<TASK_ID>-result.md`

Include:

- Final status: `SUCCESS` | `NEEDS_REVIEW` | `BLOCKED`
- List of changed files
- Commands run + results (pass/fail)
- Any discovered scope changes (stop and document instead of expanding silently)
- Follow-up steps for Claude (if any)

## Scope-change protocol

If you discover you need to modify files outside `Allowed paths`:

1. **STOP** — do not make those changes.
2. Write a scope-change request to the result file.
3. Set status to `BLOCKED`.
