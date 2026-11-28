#!/usr/bin/env bash
# repo-settings.sh OWNER/REPO [labels.yml] [--planning] [--no-ci-check]
# Applies the kit's GitHub settings to one repo: labels, secret scanning + push protection,
# and protection for main.
#   code repos (default): changes only through PRs, CI check "check" must pass, no force pushes,
#                         enforced for admins too, so agents using your token cannot push to main.
#   --planning:           the planner commits docs straight to main, so only force pushes and
#                         branch deletion are blocked.
# Safe to run again. Needs gh signed in with admin rights on the repo.
set -euo pipefail

REPO="${1:?usage: repo-settings.sh OWNER/REPO [labels.yml] [--no-ci-check]}"
LABELS="${2:-$(dirname "$0")/../labels.yml}"
REQUIRE_CI=1; PLANNING=0
for a in "$@"; do
  [ "$a" = "--no-ci-check" ] && REQUIRE_CI=0
  [ "$a" = "--planning" ] && PLANNING=1
done
case "$LABELS" in --*) LABELS="$(dirname "$0")/../labels.yml" ;; esac
[ -f "$LABELS" ] || LABELS="$(dirname "$0")/../labels.yml"

echo "Settings for $REPO"

# ---------------------------------------------------------------- labels
echo "  labels from $LABELS"
name=""; color=""; desc=""
flush() {
  if [ -n "$name" ]; then
    gh label create "$name" -R "$REPO" --color "${color:-ededed}" --description "$desc" --force >/dev/null
    printf "    %s\n" "$name"
  fi
  name=""; color=""; desc=""
}
while IFS= read -r line; do
  case "$line" in
    "- name:"*)       flush; name=$(echo "${line#*name:}" | sed 's/^ *//; s/^"//; s/"$//') ;;
    *"color:"*)       color=$(echo "${line#*color:}" | sed 's/^ *//; s/"//g') ;;
    *"description:"*) desc=$(echo "${line#*description:}" | sed 's/^ *//; s/^"//; s/"$//') ;;
  esac
done < "$LABELS"
flush

# ---------------------------------------------------------------- secret scanning
echo "  secret scanning and push protection"
gh api -X PATCH "repos/$REPO" --silent \
  -f "security_and_analysis[secret_scanning][status]=enabled" \
  -f "security_and_analysis[secret_scanning_push_protection][status]=enabled" \
  || echo "    could not enable (repo must be public, or the plan must include it)"

# ---------------------------------------------------------------- branch protection
# No required approvals: GitHub does not let you approve your own PR, so a solo owner would be
# blocked. The owner still reviews and merges every PR; CODEOWNERS requests the review.
if [ "$PLANNING" -eq 1 ]; then
  echo "  protecting main (planning: no force pushes or deletion)"
  BODY='{"required_status_checks":null,"enforce_admins":false,"required_pull_request_reviews":null,"restrictions":null,"allow_force_pushes":false,"allow_deletions":false}'
else
  echo "  protecting main (PRs only, CI required, applies to admins)"
  if [ "$REQUIRE_CI" -eq 1 ]; then CHECKS='{"strict":false,"contexts":["check"]}'; else CHECKS='null'; fi
  BODY='{"required_status_checks":'"$CHECKS"',"enforce_admins":true,"required_pull_request_reviews":{"required_approving_review_count":0},"restrictions":null,"allow_force_pushes":false,"allow_deletions":false}'
fi
echo "$BODY" | gh api -X PUT "repos/$REPO/branches/main/protection" --silent --input - \
  || echo "    could not protect main (does the branch exist yet?)"

echo "  done"
