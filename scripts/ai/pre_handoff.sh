#!/usr/bin/env bash
# pre_handoff.sh — Validates state before each AI handoff
# Usage: ./scripts/ai/pre_handoff.sh <claude_to_codex|codex_to_gemini|gemini_to_claude>
set -euo pipefail

MODE="${1:-}"
if [[ -z "${MODE}" ]]; then
  echo "Usage: $0 <claude_to_codex|codex_to_gemini|gemini_to_claude>"
  exit 2
fi

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

# ─── 1. Repo sanity ────────────────────────────────────────────────────────────
if ! git rev-parse --is-inside-work-tree &>/dev/null; then
  echo "ERROR: Not inside a git repository. Run 'git init' first."
  exit 1
fi
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
BASE="${BASE_BRANCH:-origin/main}"

echo "━━━ Pre-handoff check: ${MODE} (branch: ${BRANCH}) ━━━"

# ─── 2. Clean working tree ─────────────────────────────────────────────────────
if [[ -n "$(git status --porcelain)" ]]; then
  echo "ERROR: Working tree is not clean. Commit or stash all changes before handoff."
  git status --short
  exit 1
fi
echo "✅ Working tree is clean"

# ─── 3. Required files exist ───────────────────────────────────────────────────
req_files=(
  "docs/ai-memory/active-task.md"
  "docs/ai-memory/worklog.md"
  "docs/ai-memory/decisions.md"
)
for f in "${req_files[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: Missing required file: $f"
    exit 1
  fi
done
echo "✅ Required memory files exist"

# ─── 4. LOCK validation ────────────────────────────────────────────────────────
LOCK="docs/ai-memory/LOCK.json"
if [[ -f "$LOCK" ]]; then
  python3 scripts/ai/validate_lock.py "$MODE" "$BRANCH" "$LOCK"
else
  echo "WARN: LOCK.json not found. Recommended to add repo lock to prevent overlap."
fi

# ─── 5. Diff scope check ───────────────────────────────────────────────────────
# Only run scope check if there are commits beyond base
if git merge-base --is-ancestor "${BASE}" HEAD 2>/dev/null; then
  python3 scripts/ai/check_scope.py "$BASE" "$MODE"
else
  echo "WARN: Cannot compare to ${BASE} (no common ancestor or base not fetched). Skipping scope check."
fi

# ─── 6. Mode-specific checks ───────────────────────────────────────────────────
TID="$(python3 scripts/ai/task_id.py 2>/dev/null || echo 'UNKNOWN')"

case "$MODE" in
  claude_to_codex)
    python3 scripts/ai/validate_active_task.py "docs/ai-memory/active-task.md"
    ;;
  codex_to_gemini)
    CHECKS_LOG="docs/ai-memory/_handoffs/${TID}/checks.log"
    if [[ ! -f "$CHECKS_LOG" ]]; then
      echo "WARN: checks.log not found at ${CHECKS_LOG}. Generate test/linter output before Gemini audit."
    else
      echo "✅ checks.log found"
    fi
    CODEX_RESULT="docs/ai-memory/_inbox/codex/${TID}-result.md"
    if [[ ! -f "$CODEX_RESULT" ]]; then
      echo "WARN: Codex result not found at ${CODEX_RESULT}. Ensure Codex has written its report."
    else
      echo "✅ Codex result found"
    fi
    ;;
  gemini_to_claude)
    AUDIT="docs/ai-memory/_inbox/gemini/${TID}-audit.md"
    if [[ ! -f "$AUDIT" ]]; then
      echo "ERROR: Missing Gemini audit: ${AUDIT}"
      echo "       Ensure Gemini has written its report before running this check."
      exit 1
    fi
    echo "✅ Gemini audit found"
    ;;
  *)
    echo "ERROR: Unknown mode: $MODE"
    echo "Valid modes: claude_to_codex | codex_to_gemini | gemini_to_claude"
    exit 2
    ;;
esac

echo ""
echo "✅ All pre-handoff checks passed for mode: ${MODE} on branch: ${BRANCH}"
