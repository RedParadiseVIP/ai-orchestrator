#!/usr/bin/env bash
# generate_handoff.sh — Generates a complete handoff packet for a given task ID.
# Usage: bash scripts/ai/generate_handoff.sh <TASK_ID> [base_branch]
# Produces: diff.patch, checks.log stub, and populates audit_packet.md
set -euo pipefail

TASK_ID="${1:-}"
if [[ -z "${TASK_ID}" ]]; then
  TASK_ID="$(python3 scripts/ai/task_id.py)"
fi
if [[ "${TASK_ID}" == "NONE" ]]; then
  echo "ERROR: No Task ID found. Run init_task.sh first or provide TASK_ID as argument."
  exit 1
fi

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

BASE="${2:-origin/main}"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
COMMIT="$(git rev-parse HEAD)"
NOW="$(date -Iseconds 2>/dev/null || python3 -c 'import datetime; print(datetime.datetime.now().isoformat())')"

HANDOFF_DIR="docs/ai-memory/_handoffs/${TASK_ID}"
mkdir -p "${HANDOFF_DIR}"

# ─── 1. Generate diff.patch ────────────────────────────────────────────────────
echo "Generating diff.patch..."
git diff "${BASE}...HEAD" > "${HANDOFF_DIR}/diff.patch" || true
LINES_IN_DIFF=$(wc -l < "${HANDOFF_DIR}/diff.patch" || echo "0")
echo "  → ${HANDOFF_DIR}/diff.patch (${LINES_IN_DIFF} lines)"

# ─── 2. Generate checks.log stub ──────────────────────────────────────────────
CHECKS_LOG="${HANDOFF_DIR}/checks.log"
if [[ ! -f "${CHECKS_LOG}" ]]; then
  echo "Generating checks.log stub..."
  cat > "${CHECKS_LOG}" <<EOF
# Checks Log — Task ${TASK_ID}
# Generated: ${NOW}
# Branch: ${BRANCH}
# Commit: ${COMMIT}
#
# Replace this stub with actual test/linter output.
# Example commands to run:
#   npm test 2>&1 | tee ${CHECKS_LOG}
#   python -m pytest 2>&1 | tee -a ${CHECKS_LOG}
#   npm run lint 2>&1 | tee -a ${CHECKS_LOG}
#
# Status: STUB — run actual tests before Gemini audit

TODO: run project tests and linters, append output here.
EOF
  echo "  → ${CHECKS_LOG} (stub — fill with actual test output)"
else
  echo "  → ${CHECKS_LOG} already exists, skipping"
fi

# ─── 3. Generate audit_packet.md ──────────────────────────────────────────────
echo "Generating audit_packet.md..."
PACKET="${HANDOFF_DIR}/audit_packet.md"

# Read codex result status if it exists
CODEX_RESULT="docs/ai-memory/_inbox/codex/${TASK_ID}-result.md"
CODEX_STATUS="NOT_FOUND"
if [[ -f "${CODEX_RESULT}" ]]; then
  CODEX_STATUS="$(grep -oP '(?<=Final Status: ).*' "${CODEX_RESULT}" 2>/dev/null || echo 'SEE FILE')"
fi

cat > "${PACKET}" <<EOF
# Codex → Gemini Audit Packet

## Header
- **Task ID:** ${TASK_ID}
- **Branch:** ${BRANCH}
- **From:** Codex (executor) via Claude (leader)
- **To:** Gemini (Auditor)
- **Generated at:** ${NOW}
- **Commit:** ${COMMIT}
- **Codex Status:** ${CODEX_STATUS}

## Context

Audit the changes below against the project's decisions and task objectives.
**Do NOT invent information outside the files referenced here.**

## Files to read (in order)

1. \`docs/ai-memory/active-task.md\` — objective and acceptance criteria
2. \`docs/ai-memory/decisions.md\` — architectural principles and active decisions
3. \`docs/ai-memory/_handoffs/${TASK_ID}/diff.patch\` — exact changes made
4. \`docs/ai-memory/_handoffs/${TASK_ID}/checks.log\` — test/linter output
5. \`docs/ai-memory/_inbox/codex/${TASK_ID}-result.md\` — Codex execution report

## Diff Summary

$(git diff --stat "${BASE}...HEAD" 2>/dev/null || echo "Could not compute diff stats")

## Audit Tasks

1. Verify the changes fulfill the stated objective without violating decisions/standards.
2. List risks: security, performance, maintainability, DX, regressions.
3. Classify findings: \`must-fix\` | \`should-fix\` | \`nice-to-have\`.
4. Ask for missing evidence (tests, edge cases).

## Required Output

Save your report to: \`docs/ai-memory/_inbox/gemini/${TASK_ID}-audit.md\`

Use the format from: \`docs/ai-memory/_handoffs/TEMPLATE/audit_packet.md\`
EOF

echo "  → ${PACKET}"

echo ""
echo "✅ Handoff packet ready for task ${TASK_ID}:"
echo "   ${HANDOFF_DIR}/"
echo "   ├── diff.patch"
echo "   ├── checks.log"
echo "   └── audit_packet.md"
echo ""
echo "Next → Share audit_packet.md with Gemini (Gem / PR / CI)."
