#!/usr/bin/env bash
# init_task.sh — Initializes a new task: creates branch, generates Task ID, populates active-task.md
# Usage: bash scripts/ai/init_task.sh <slug> [project_prefix]
# Example: bash scripts/ai/init_task.sh "add-auth" "CAMS"
set -euo pipefail

SLUG="${1:-}"
if [[ -z "${SLUG}" ]]; then
  echo "Usage: $0 <slug> [project_prefix]"
  echo "Example: $0 add-auth CAMS"
  exit 2
fi

PREFIX="${2:-PROJ}"
DATE="$(date +%Y%m%d)"
TASK_ID="${PREFIX}-${DATE}-${SLUG}"
BRANCH="feature/${TASK_ID}"

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

# ─── 1. Check we're not mid-task ───────────────────────────────────────────────
EXISTING_TASK="$(python3 scripts/ai/task_id.py 2>/dev/null || echo 'NONE')"
if [[ "${EXISTING_TASK}" != "NONE" ]]; then
  echo "WARN: active-task.md already has Task ID: ${EXISTING_TASK}"
  echo "      Complete or close that task before starting a new one."
  read -rp "Continue anyway? (y/N) " CONFIRM
  [[ "${CONFIRM:-N}" =~ ^[Yy]$ ]] || exit 1
fi

# ─── 2. Ensure main is up to date ─────────────────────────────────────────────
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if git ls-remote --heads origin main &>/dev/null; then
  echo "Fetching origin/main..."
  git fetch origin main --quiet || echo "WARN: Could not fetch origin/main"
fi

# ─── 3. Create branch ─────────────────────────────────────────────────────────
if git show-ref --verify --quiet "refs/heads/${BRANCH}"; then
  echo "Branch ${BRANCH} already exists. Switching to it."
  git checkout "${BRANCH}"
else
  echo "Creating branch: ${BRANCH}"
  git checkout -b "${BRANCH}"
fi

# ─── 4. Create _handoffs directory for this task ──────────────────────────────
HANDOFF_DIR="docs/ai-memory/_handoffs/${TASK_ID}"
mkdir -p "${HANDOFF_DIR}"
mkdir -p "docs/ai-memory/_inbox/codex"
mkdir -p "docs/ai-memory/_inbox/gemini"

# ─── 5. Populate active-task.md ───────────────────────────────────────────────
NOW="$(date -Iseconds 2>/dev/null || python3 -c 'import datetime; print(datetime.datetime.now().isoformat())')"

cat > "docs/ai-memory/active-task.md" <<EOF
# Active Task

Task ID: ${TASK_ID}
Branch: ${BRANCH}
Owner (human): 
Claude leader session: 
Status: PLANNING
Last updated: ${NOW}

---

## Objective
*(One paragraph: what "done" means for this task. Fill this before handoff to Codex.)*

## Non-goals
*(List what is explicitly out of scope)*

## Constraints
- Do not break: *(areas)*
- Performance budget: *(if any)*
- Security constraints: *(if any)*

## Scope

**Allowed paths:**
- *(glob/path)*

**Forbidden paths (always):**
- docs/ai-memory/active-task.md
- docs/ai-memory/worklog.md
- docs/ai-memory/decisions.md
- docs/ai-memory/LOCK.json
- CLAUDE.md
- AGENTS.md

## Acceptance criteria
- [ ] Tests: *(what must pass)*
- [ ] Behavior: *(what must be observable)*
- [ ] Docs: *(if documentation required)*

## Current plan (Claude)
- Step 1:
- Step 2:
- Step 3:

## Handoff status
| Step | Status |
|---|---|
| Claude → Codex | PENDING |
| Codex → Gemini | PENDING |
| Gemini → Claude | PENDING |
EOF

# ─── 6. Update LOCK.json ──────────────────────────────────────────────────────
COMMIT="$(git rev-parse HEAD)"
EXPIRES="$(python3 -c "import datetime; print((datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=4)).isoformat())")"

cat > "docs/ai-memory/LOCK.json" <<EOF
{
  "task_id": "${TASK_ID}",
  "branch": "${BRANCH}",
  "lock_owner": "claude",
  "created_at": "${NOW}",
  "expires_at": "${EXPIRES}",
  "scope_paths": [],
  "last_commit": "${COMMIT}",
  "status": "LOCKED"
}
EOF

# ─── 7. Append to worklog.md ──────────────────────────────────────────────────
WORKLOG="docs/ai-memory/worklog.md"
WORKLOG_ENTRY="\n### ${NOW} — Task ${TASK_ID} — Claude\n- Summary: Task initialized via init_task.sh\n- Branch: ${BRANCH}\n- Status: PLANNING\n- Notes: Fill in Objective, Allowed paths, and Acceptance criteria before handoff.\n"
# Insert after "## Entries" line
python3 -c "
import sys, re
content = open('${WORKLOG}', encoding='utf-8').read()
entry = '${WORKLOG_ENTRY}'
entry = entry.replace('\n', '\n')  # already has real newlines
# Insert after '## Entries' header
new_content = re.sub(r'(## Entries\n)', r'\1\n' + entry + '\n', content, count=1)
if new_content == content:
    new_content = content + '\n' + entry
open('${WORKLOG}', 'w', encoding='utf-8').write(new_content)
print('Worklog updated')
" 2>/dev/null || echo "WARN: Could not update worklog.md automatically. Add entry manually."

# ─── 8. Done ──────────────────────────────────────────────────────────────────
echo ""
echo "✅ Task initialized:"
echo "   Task ID: ${TASK_ID}"
echo "   Branch:  ${BRANCH}"
echo "   Status:  PLANNING"
echo ""
echo "Next steps:"
echo "  1. Edit docs/ai-memory/active-task.md (fill Objective, Scope, Criteria, Plan)"
echo "  2. Use /handoff-codex skill in Claude to generate the handoff packet"
echo "  3. Run: bash scripts/ai/pre_handoff.sh claude_to_codex"
