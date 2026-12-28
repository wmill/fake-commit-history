#!/usr/bin/env bash
# Generates one commit per day, every day, at exactly 03:14:15, since 2012.
# Work-life balance is a myth propagated by people with gaps in their graph.
set -euo pipefail

START="${START:-2012-01-01}"
END="${END:-$(date +%Y-%m-%d)}"

messages=(
  "fix typo"
  "fix typo (again)"
  "fix typo in typo fix"
  "synergize the blockchain"
  "refactor vibes"
  "add tests (trust me)"
  "commit to keep the streak alive"
  "wip"
  "wip wip"
  "final fix"
  "final fix v2"
  "final_fix_v2_REAL"
  "revert final fix"
  "update PROGRESS.md (it is important)"
  "leverage cross-functional paradigms"
  "remove console.log"
  "add console.log back, needed it"
  "make it pop"
  "10x'd the codebase"
  "rewrite in rust (in spirit)"
  "pivot to web3"
  "pivot away from web3"
  "add AI"
  "move fast, break things"
  "unbreak things"
  "it works on my machine"
  "optimize nothing in particular"
  "ship it"
  "rubber duck said this was fine"
  "address PR feedback from myself"
  "bump version to something bigger"
  "the grind does not stop"
  "please hire me"
  "please hire me (professional tone)"
  "minor changes"
  "major changes (disguised as minor changes)"
  "asdf"
  "small cleanup"
  "deploy on friday because I fear nothing"
  "one more commit before bed"
)

commit_msg() {
  local d="$1" n="$2"
  case "$d" in
    2012-12-21) echo "world did not end, shipping anyway"; return ;;
    2038-01-19) echo "Y2K38 drill: passed"; return ;;
  esac
  case "${d:5}" in
    01-01) echo "new year, same grind"; return ;;
    02-14) echo "valentine's day: spent it with my true love (git)"; return ;;
    02-29) echo "leap day hustle"; return ;;
    04-01) echo "this commit is not a joke"; return ;;
    10-31) echo "spooky commit 🎃"; return ;;
    12-25) echo "merry commitmas"; return ;;
    12-31) echo "last commit of the year (until 03:14:15 tomorrow)"; return ;;
  esac
  if (( n % 100 == 0 )); then
    echo "day $n of never taking a day off"
    return
  fi
  echo "${messages[$(( (n * 7) % ${#messages[@]} ))]}"
}

progress_entry() {
  echo "$1: still going. 10x engineer status: maintained. (day $2)"
}

# Let backfill.py reuse the daily material without restarting the universe.
if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
  return
fi

cat > README.md <<'EOF'
# fake-commit-history

Enterprise-grade daily commit infrastructure.

- 14 years.
- Zero days off.
- Every commit at exactly 03:14:15. Consistency is a soft skill.

Ask me about work-life balance.
EOF
echo "# PROGRESS" > PROGRESS.md
echo >> PROGRESS.md

d="$START"
n=1
while [[ "$d" < "$END" || "$d" == "$END" ]]; do
  progress_entry "$d" "$n" >> PROGRESS.md
  git add README.md PROGRESS.md generate.sh
  GIT_AUTHOR_DATE="${d}T03:14:15" GIT_COMMITTER_DATE="${d}T03:14:15" \
    git -c commit.gpgsign=false commit -q --no-verify -m "$(commit_msg "$d" "$n")"
  d="$(date -j -v+1d -f %Y-%m-%d "$d" +%Y-%m-%d)"
  n=$((n + 1))
done

echo "Done: $((n - 1)) commits from $START to $END."
