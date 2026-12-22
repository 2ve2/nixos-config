#!/usr/bin/env python3
"""Stop hook: ask the agent once to report Git state it left uncommitted or unpushed.

Reads the hook event JSON on stdin. Prints a block decision when the repository
has uncommitted files or unpushed commits that this session touched and the
agent has not yet been asked about; otherwise prints nothing so the turn ends.
It never changes the repository.
"""

import hashlib
import json
import os
import re
import subprocess
import sys
from datetime import datetime
from pathlib import Path


def git(cwd, *args):
    try:
        result = subprocess.run(
            ["git", "-C", cwd, *args], capture_output=True, text=True, timeout=8
        )
    except (OSError, subprocess.TimeoutExpired):
        return None
    return result.stdout.rstrip("\n") if result.returncode == 0 else None


def session_start(transcript):
    """Timestamp of the transcript's first record, or None when unknown."""
    try:
        with open(transcript, encoding="utf-8", errors="replace") as handle:
            first = handle.readline()
    except OSError:
        return None
    match = re.search(r'"timestamp"\s*:\s*"([^"]+)"', first)
    if not match:
        return None
    try:
        return datetime.fromisoformat(match[1].replace("Z", "+00:00")).timestamp()
    except ValueError:
        return None


def touched_since(top, status, start):
    """True when a commit or a changed file is newer than the session start."""
    if start is None:
        return True
    head_time = git(top, "log", "-1", "--format=%ct")
    if head_time and float(head_time) >= start:
        return True
    for row in status.splitlines():
        path = row[3:].split(" -> ")[-1].strip('"')
        try:
            if os.lstat(os.path.join(top, path)).st_mtime >= start:
                return True
        except OSError:
            return True  # Deleted files have no mtime.
    return False


def main():
    try:
        event = json.load(sys.stdin)
    except ValueError:
        return
    if not isinstance(event, dict) or event.get("stop_hook_active"):
        return
    top = git(event.get("cwd") or os.getcwd(), "rev-parse", "--show-toplevel")
    if not top:
        return
    status = git(top, "status", "--porcelain") or ""
    ahead = git(top, "rev-list", "--count", "@{upstream}..HEAD") or "0"
    unpushed = int(ahead) if ahead.isdigit() else 0
    if not status and not unpushed:
        return
    if not touched_since(top, status, session_start(event.get("transcript_path") or "")):
        return

    # Ask once per session and exact Git state, so the reminder cannot loop.
    head = git(top, "rev-parse", "HEAD") or ""
    fingerprint = hashlib.sha256(f"{top}\n{head}\n{status}\n{unpushed}".encode()).hexdigest()
    session = re.sub(r"[^A-Za-z0-9_.-]", "_", str(event.get("session_id") or "unknown"))[:120]
    state_home = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
    marker = Path(state_home) / "agent-done-check" / session
    try:
        if marker.read_text() == fingerprint:
            return
    except OSError:
        pass
    try:
        marker.parent.mkdir(parents=True, exist_ok=True)
        marker.write_text(fingerprint)
    except OSError:
        return  # Without a marker the reminder could repeat.

    parts = []
    if status:
        parts.append(f"{len(status.splitlines())} uncommitted file(s)")
    if unpushed:
        parts.append(f"{unpushed} unpushed commit(s)")
    branch = git(top, "rev-parse", "--abbrev-ref", "HEAD") or "?"
    reason = (
        f"{top} on {branch} has {' and '.join(parts)}. "
        "Tell the user in one line what is committed, pushed, and activated. "
        "Report only: do not commit or push unless the user asked."
    )
    print(json.dumps({"decision": "block", "reason": reason}))


if __name__ == "__main__":
    main()
