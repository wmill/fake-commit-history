#!/usr/bin/env python3
"""Retroactively maintain a perfect attendance record."""

import argparse
from datetime import date, timedelta
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
LOG = ROOT / "PROGRESS.md"
START = date(2012, 1, 1)


def missing_days(lines, end):
    if lines[:2] != ["# PROGRESS", ""]:
        raise SystemExit("Unexpected PROGRESS.md header.")
    existing = [date.fromisoformat(line.split(":")[0]) for line in lines[2:]]
    if existing != sorted(set(existing)) or (existing and existing[0] < START):
        raise SystemExit("Expected unique, chronological dates starting in 2012 or later.")
    recorded = set(existing)
    calendar = (START + timedelta(days=i) for i in range((end - START).days + 1))
    return [day for day in calendar if day not in recorded]


def add_day(lines, day):
    number = (day - START).days + 1
    entry, message = subprocess.check_output(
        ["bash", "-c", 'source ./generate.sh; progress_entry "$@"; commit_msg "$@"',
         "backfill", str(day), str(number)], cwd=ROOT, text=True
    ).splitlines()
    # Earlier gaps have already been filled, so the day determines the row.
    lines.insert(number + 1, entry)
    timestamp = f"{day}T03:14:15"
    original = LOG.read_bytes()
    LOG.write_text("\n".join(lines) + "\n")
    result = subprocess.run(
        ["git", "-c", "commit.gpgsign=false", "commit", "-q", "--no-verify",
         "-m", message, "--only", "--", LOG.name],
        cwd=ROOT,
        env=dict(os.environ, GIT_AUTHOR_DATE=timestamp, GIT_COMMITTER_DATE=timestamp),
    )
    if result.returncode:
        LOG.write_bytes(original)
        raise SystemExit(f"Could not commit {day}. Fix the Git error and rerun.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dry-run", action="store_true", help="preview without committing")
    parser.add_argument("--end", type=date.fromisoformat, default=date.today(),
                        help="last day to include (YYYY-MM-DD, defaults to today)")
    args = parser.parse_args()
    if args.end > date.today():
        parser.error("Even a 10x engineer cannot backfill the future.")
    if subprocess.check_output(["git", "status", "--porcelain", "--", LOG.name], cwd=ROOT):
        parser.error("Commit or stash changes to PROGRESS.md first.")

    lines = LOG.read_text().splitlines()
    days = missing_days(lines, args.end)
    if not days:
        print("No days missing. Work-life balance successfully avoided.")
        return
    print(f"{len(days)} missing day(s) from {days[0]} through {days[-1]}.")
    if args.dry_run:
        return
    for day in days:
        add_day(lines, day)
    print("Perfect attendance restored.")


if __name__ == "__main__":
    main()
