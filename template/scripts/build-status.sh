#!/usr/bin/env bash
# Writes docs/status.md: open issues and PRs across the planning repo and the code repos in kit.yml.
# Used by the docs workflow; also runs locally with a signed-in gh.
set -euo pipefail

cd "$(dirname "$0")/.."
OUT=docs/status.md

planning=$(awk -F': *' '/^planning_repo:/{print $2}' kit.yml | awk '{print $1}')
repos=$(awk '/^repos:/{f=1;next} f&&/^[^ #]/{f=0} f&&/^ *- /{sub(/^ *- */,"");print $1}' kit.yml)

{
  echo "# Status"
  echo
  echo "Generated $(date -u '+%Y-%m-%d %H:%M UTC') from GitHub."
  echo
  echo "| Repo | Ready | In progress | Needs human | Blocked | Open PRs |"
  echo "|---|--:|--:|--:|--:|--:|"
  for r in $planning $repos; do
    count() { gh issue list -R "$r" --state open --label "$1" --limit 500 --json number --jq length 2>/dev/null || echo "?"; }
    prs=$(gh pr list -R "$r" --state open --limit 500 --json number --jq length 2>/dev/null || echo "?")
    echo "| [$r](https://github.com/$r) | $(count ready-for-agent) | $(count in-progress) | $(count needs-human) | $(count blocked) | $prs |"
  done
  echo
  for r in $repos; do
    echo "## $r"
    echo
    gh issue list -R "$r" --state open --limit 50 --json number,title,labels \
      --jq '.[] | "- #\(.number) \(.title)" + (if (.labels|length)>0 then " (" + ([.labels[].name]|join(", ")) + ")" else "" end)' \
      2>/dev/null || echo "_Could not read issues._"
    echo
  done
} > "$OUT"

echo "Wrote $OUT"
