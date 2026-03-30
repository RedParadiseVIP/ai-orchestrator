#!/usr/bin/env python3
"""
validate_lock.py — Validates LOCK.json consistency.
Usage: python3 scripts/ai/validate_lock.py <mode> <current_branch> <lock_file>
"""
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

MODE = sys.argv[1] if len(sys.argv) > 1 else ""
CURRENT_BRANCH = sys.argv[2] if len(sys.argv) > 2 else ""
LOCK_FILE = sys.argv[3] if len(sys.argv) > 3 else "docs/ai-memory/LOCK.json"

lock_path = Path(LOCK_FILE)
if not lock_path.exists():
    print(f"WARN: Lock file not found: {LOCK_FILE}")
    sys.exit(0)

with open(lock_path, encoding="utf-8") as f:
    lock = json.load(f)

status = lock.get("status", "FREE")
owner = lock.get("lock_owner", "none")
branch = lock.get("branch", "")
task_id = lock.get("task_id", "NONE")
expires_at_str = lock.get("expires_at", "")

# Parse expiry
now = datetime.now(timezone.utc)
if expires_at_str:
    try:
        # Handle both Z suffix and offset formats
        expires_at = datetime.fromisoformat(expires_at_str.replace("Z", "+00:00"))
        if now > expires_at and status == "LOCKED":
            print(f"WARN: Lock expired at {expires_at_str}. Consider releasing it if abandoned.")
    except ValueError:
        print(f"WARN: Could not parse expires_at: {expires_at_str}")

# Mode-specific lock checks
if MODE == "claude_to_codex":
    if status == "LOCKED" and owner not in ("claude", "none"):
        print(f"ERROR: Lock is held by '{owner}', not 'claude'. Cannot hand off to Codex.")
        print(f"       Release the lock first, or confirm the lock owner is correct.")
        sys.exit(1)

elif MODE == "codex_to_gemini":
    if status == "LOCKED" and owner not in ("codex", "none"):
        print(f"ERROR: Lock is held by '{owner}', expected 'codex'. Cannot hand off to Gemini.")
        sys.exit(1)
    if branch and CURRENT_BRANCH and branch != CURRENT_BRANCH:
        print(f"ERROR: Lock branch '{branch}' != current branch '{CURRENT_BRANCH}'.")
        sys.exit(1)

elif MODE == "gemini_to_claude":
    # Gemini outputs are read-only; just warn if lock state is odd
    if status == "LOCKED" and owner not in ("codex", "none", "claude"):
        print(f"WARN: Lock owner is '{owner}' during gemini_to_claude. Expected codex or free.")

print(f"OK: Lock validation passed (status={status}, owner={owner}, task={task_id})")
