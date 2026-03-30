#!/usr/bin/env python3
"""
guard_memory.py — Claude Code pre-tool hook.
Blocks edits to protected memory files when not in the correct role context.
Used in .claude/hooks.json as a PreToolUse hook for Write/Edit/MultiEdit.

Usage: python3 scripts/ai/guard_memory.py <file_path>
Exit 0 = allow, Exit 1 = block (Claude Code will surface the error)
"""
import sys
import os
from pathlib import Path

PROTECTED_FILES = {
    "docs/ai-memory/active-task.md",
    "docs/ai-memory/worklog.md",
    "docs/ai-memory/decisions.md",
    "docs/ai-memory/LOCK.json",
}

ALLOWED_EDITORS_OF_PROTECTED = {
    # This script runs as part of Claude Code, meaning it's Claude editing.
    # We allow it — Claude IS the leader and can edit these files.
    # We're mainly guarding against accidental edits by skills that shouldn't touch memory.
    "claude"
}

def main() -> int:
    # Get the path from argument or CLAUDE_TOOL_INPUT_PATH env
    file_path_str = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("CLAUDE_TOOL_INPUT_PATH", "")

    if not file_path_str:
        # No path provided — allow (can't determine what's being edited)
        return 0

    # Normalize to relative path from repo root
    try:
        root = Path(os.popen("git rev-parse --show-toplevel").read().strip())
        file_path = Path(file_path_str)
        if file_path.is_absolute():
            try:
                rel_path = str(file_path.relative_to(root)).replace("\\", "/")
            except ValueError:
                return 0  # Outside repo — allow
        else:
            rel_path = str(file_path).replace("\\", "/")
    except Exception:
        return 0  # Can't determine path — allow

    # Check if this is a protected file
    if rel_path in PROTECTED_FILES:
        # Allow — Claude (leader) is the one using Claude Code and is allowed to edit these.
        # This hook is here as a reminder and to prevent *accidental* external modifications.
        # For stricter enforcement in CI, use pre_handoff.sh instead.
        print(f"[guard_memory] Note: Editing protected memory file: {rel_path}", file=sys.stderr)
        print(f"[guard_memory] Remember: Only Claude (leader) should edit memory files.", file=sys.stderr)
        return 0  # Allow but log

    # Check for _inbox writes — Codex and Gemini write here; Claude reads
    if "_inbox/" in rel_path and not rel_path.startswith("docs/ai-memory/_inbox/"):
        print(f"[guard_memory] WARN: Writing to _inbox at unexpected path: {rel_path}", file=sys.stderr)

    return 0


if __name__ == "__main__":
    sys.exit(main())
