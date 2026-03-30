#!/usr/bin/env bash
# install.sh — Linux/Mac installer for the AI Orchestration Framework
# Usage: bash install.sh [target_dir] [--force] [--prefix PROJECT_PREFIX]
# Example: bash install.sh ~/projects/my-app --prefix MYPROJ
set -euo pipefail

FRAMEWORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-.}"
FORCE=false
PREFIX="PROJ"

# Parse args
for arg in "$@"; do
  case "$arg" in
    --force)  FORCE=true ;;
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
  esac
done

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

echo ""
echo "━━━ AI Orchestration Framework Installer ━━━"
echo "Framework source : $FRAMEWORK_DIR"
echo "Install target   : $TARGET_DIR"
echo "Project prefix   : $PREFIX"
echo "Force overwrite  : $FORCE"
echo ""

copy_file() {
  local src="$1"
  local dst="$2"
  local src_path="${FRAMEWORK_DIR}/${src}"
  local dst_path="${TARGET_DIR}/${dst}"
  local dst_dir
  dst_dir="$(dirname "$dst_path")"

  if [[ ! -f "$src_path" ]]; then
    echo "  ⚠  Source not found, skipping: $src"
    return
  fi
  if [[ -f "$dst_path" ]] && ! $FORCE; then
    echo "  ⚠  Already exists (skipping): $dst"
    return
  fi
  mkdir -p "$dst_dir"
  cp "$src_path" "$dst_path"
  echo "  → $dst"
}

copy_file "CLAUDE.md"                                          "CLAUDE.md"
copy_file "AGENTS.md"                                          "AGENTS.md"
copy_file ".gemini/GEMINI.md"                                  ".gemini/GEMINI.md"
copy_file ".claude/hooks.json"                                 ".claude/hooks.json"
copy_file ".claude/skills/handoff-codex.md"                    ".claude/skills/handoff-codex.md"
copy_file ".claude/skills/audit-gemini.md"                     ".claude/skills/audit-gemini.md"
copy_file ".claude/skills/update-memory.md"                    ".claude/skills/update-memory.md"
copy_file ".claude/skills/incorporate-audit.md"                ".claude/skills/incorporate-audit.md"
copy_file "docs/ai-memory/active-task.md"                      "docs/ai-memory/active-task.md"
copy_file "docs/ai-memory/worklog.md"                          "docs/ai-memory/worklog.md"
copy_file "docs/ai-memory/decisions.md"                        "docs/ai-memory/decisions.md"
copy_file "docs/ai-memory/LOCK.json"                           "docs/ai-memory/LOCK.json"
copy_file "docs/ai-memory/_handoffs/TEMPLATE/claude_to_codex.md"  "docs/ai-memory/_handoffs/TEMPLATE/claude_to_codex.md"
copy_file "docs/ai-memory/_handoffs/TEMPLATE/audit_packet.md"     "docs/ai-memory/_handoffs/TEMPLATE/audit_packet.md"
copy_file "docs/ai-memory/_inbox/codex/TASK_ID-result.md.template" "docs/ai-memory/_inbox/codex/TASK_ID-result.md.template"
copy_file "docs/ai-memory/_inbox/gemini/TASK_ID-audit.md.template" "docs/ai-memory/_inbox/gemini/TASK_ID-audit.md.template"
copy_file "docs/gemini-audit-prompt.md"                        "docs/gemini-audit-prompt.md"
copy_file "scripts/ai/pre_handoff.sh"                          "scripts/ai/pre_handoff.sh"
copy_file "scripts/ai/check_scope.py"                          "scripts/ai/check_scope.py"
copy_file "scripts/ai/validate_lock.py"                        "scripts/ai/validate_lock.py"
copy_file "scripts/ai/validate_active_task.py"                 "scripts/ai/validate_active_task.py"
copy_file "scripts/ai/task_id.py"                              "scripts/ai/task_id.py"
copy_file "scripts/ai/generate_handoff.sh"                     "scripts/ai/generate_handoff.sh"
copy_file "scripts/ai/init_task.sh"                            "scripts/ai/init_task.sh"
copy_file "scripts/ai/guard_memory.py"                         "scripts/ai/guard_memory.py"
copy_file ".github/workflows/ai-guardrails.yml"                ".github/workflows/ai-guardrails.yml"

# Make shell scripts executable
chmod +x "${TARGET_DIR}/scripts/ai/"*.sh 2>/dev/null || true

# Update .gitignore
GITIGNORE="${TARGET_DIR}/.gitignore"
ENTRIES=(
  "# AI Orchestration Framework"
  "docs/ai-memory/_handoffs/*/diff.patch"
  "docs/ai-memory/_handoffs/*/checks.log"
)
for entry in "${ENTRIES[@]}"; do
  if ! grep -qF "$entry" "$GITIGNORE" 2>/dev/null; then
    echo "$entry" >> "$GITIGNORE"
  fi
done
echo "  → .gitignore (updated)"

echo ""
echo "━━━ Install complete ━━━"
echo ""
echo "Next steps:"
echo "  1. cd $TARGET_DIR"
echo "  2. git init && git add . && git commit -m 'chore: init AI orchestration framework'"
echo "  3. Configure Gemini Gem with .gemini/GEMINI.md instructions"
echo "  4. Start first task: bash scripts/ai/init_task.sh my-feature $PREFIX"
echo ""
echo "See README.md for full documentation."
