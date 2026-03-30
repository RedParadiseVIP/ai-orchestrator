#!/usr/bin/env python3
"""
validate_active_task.py — Validates active-task.md has required fields before Claude→Codex handoff.
Usage: python3 scripts/ai/validate_active_task.py <path_to_active-task.md>
"""
import sys
import re
from pathlib import Path

TASK_FILE = sys.argv[1] if len(sys.argv) > 1 else "docs/ai-memory/active-task.md"
path = Path(TASK_FILE)

if not path.exists():
    print(f"ERROR: {TASK_FILE} not found.")
    sys.exit(1)

content = path.read_text(encoding="utf-8")
errors: list[str] = []
warnings: list[str] = []

# ─── Required fields ──────────────────────────────────────────────────────────
# Task ID
m = re.search(r"Task ID:\s*(.+)", content)
if not m or m.group(1).strip() in ("NONE", "", "<TASK_ID>"):
    errors.append("Task ID is missing or placeholder. Use init_task.sh to generate one.")

# Branch
m = re.search(r"Branch:\s*(.+)", content)
if not m or m.group(1).strip() in ("main", "", "<branch>"):
    warnings.append("Branch is 'main' or empty. Tasks should run on feature branches.")

# Status
m = re.search(r"Status:\s*(.+)", content)
if not m or m.group(1).strip() == "IDLE":
    errors.append("Status is IDLE. Update to EXECUTING before handoff to Codex.")

# Allowed paths
if "Allowed paths:" not in content and "**Allowed paths:**" not in content:
    errors.append("No 'Allowed paths' section found. Define scope before delegating to Codex.")
else:
    # Check that there's at least one concrete path (not just the placeholder)
    lines = content.splitlines()
    in_allowed = False
    concrete_paths = 0
    for line in lines:
        if "Allowed paths" in line:
            in_allowed = True
            continue
        if in_allowed and ("Forbidden paths" in line or "##" in line):
            break
        if in_allowed:
            stripped = line.strip().lstrip("- ").strip("`")
            if stripped and not stripped.startswith("(") and stripped not in ("", "*"):
                concrete_paths += 1
    if concrete_paths == 0:
        errors.append("Allowed paths section exists but has no concrete paths. Add at least one.")

# Acceptance criteria with at least one item
if "Acceptance criteria" not in content:
    warnings.append("No Acceptance criteria section found.")
elif "- [ ]" not in content and "- [x]" not in content:
    warnings.append("Acceptance criteria has no checklist items ([ ]).")

# ─── Report ───────────────────────────────────────────────────────────────────
if warnings:
    for w in warnings:
        print(f"WARN: {w}")

if errors:
    for e in errors:
        print(f"ERROR: {e}")
    print(f"\nFailed: {len(errors)} error(s) in {TASK_FILE}")
    sys.exit(1)

print(f"OK: active-task.md validation passed")
