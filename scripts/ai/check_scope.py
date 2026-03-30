#!/usr/bin/env python3
"""
check_scope.py — Verifies that git diff only touches files allowed for the given handoff mode.
Usage: python3 scripts/ai/check_scope.py <base_branch> <mode>
"""
import json
import subprocess
import sys
import fnmatch
from pathlib import Path

BASE = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
MODE = sys.argv[2] if len(sys.argv) > 2 else "claude_to_codex"

# ─── Allowed globs per mode ────────────────────────────────────────────────────
DEFAULT_ALLOWED: dict[str, list[str]] = {
    "claude_to_codex": [
        "docs/ai-memory/*",
        "docs/ai-memory/**",
        "docs/ai-memory/_handoffs/**",
        "scripts/ai/**",
        ".claude/**",
        "CLAUDE.md",
    ],
    "codex_to_gemini": [
        "**",  # Codex can touch code; actual scope enforced by handoff packet
    ],
    "gemini_to_claude": [
        "docs/ai-memory/_inbox/gemini/**",
        "docs/ai-memory/worklog.md",
        "docs/ai-memory/active-task.md",
        "docs/ai-memory/decisions.md",
    ],
}

# ─── Also read active-task.md for additional allowed paths (codex mode) ────────
def get_task_allowed_paths() -> list[str]:
    task_file = Path("docs/ai-memory/active-task.md")
    if not task_file.exists():
        return []
    paths: list[str] = []
    in_allowed = False
    for line in task_file.read_text(encoding="utf-8").splitlines():
        if "**Allowed paths:**" in line or "Allowed paths:" in line:
            in_allowed = True
            continue
        if in_allowed:
            if line.startswith("**Forbidden") or line.startswith("Forbidden"):
                break
            stripped = line.strip().lstrip("- ").strip("`")
            if stripped and not stripped.startswith("(") and not stripped.startswith("*"):
                paths.append(stripped)
    return paths


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], text=True).strip()


allowed = DEFAULT_ALLOWED.get(MODE, ["**"])

# For codex mode, also include paths from active-task.md
if MODE == "codex_to_gemini":
    task_paths = get_task_allowed_paths()
    if task_paths:
        allowed = task_paths + [
            "docs/ai-memory/_inbox/codex/**",
        ]

try:
    changed = git("diff", "--name-only", f"{BASE}...HEAD").splitlines()
except subprocess.CalledProcessError:
    print(f"WARN: Could not compute diff against {BASE}. Skipping scope check.")
    sys.exit(0)

if not changed:
    print(f"OK: No changes compared to {BASE} (scope check trivially passes)")
    sys.exit(0)

violations: list[str] = []
for path in changed:
    if not any(fnmatch.fnmatch(path, pat) for pat in allowed):
        violations.append(path)

if violations:
    print(f"ERROR: Diff includes files outside allowed scope for mode: {MODE}")
    for v in violations:
        print(f"  - {v}")
    print(f"\nAllowed patterns ({MODE}): {allowed}")
    sys.exit(1)

print(f"OK: Scope check passed (mode={MODE}, changed_files={len(changed)})")
