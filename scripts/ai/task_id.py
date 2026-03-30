#!/usr/bin/env python3
"""
task_id.py — Extracts the current Task ID from docs/ai-memory/active-task.md.
Usage: python3 scripts/ai/task_id.py
Output: Prints the Task ID to stdout (e.g., PROJ-20260330-my-feature)
"""
import re
import sys
from pathlib import Path

TASK_FILE = Path("docs/ai-memory/active-task.md")

if not TASK_FILE.exists():
    print("NONE", end="")
    sys.exit(0)

content = TASK_FILE.read_text(encoding="utf-8")
m = re.search(r"Task ID:\s*([^\n]+)", content)

if not m:
    print("NONE", end="")
    sys.exit(0)

task_id = m.group(1).strip()
if task_id in ("NONE", "", "<TASK_ID>", "TASK_ID"):
    print("NONE", end="")
    sys.exit(0)

print(task_id, end="")
