#!/usr/bin/env bash
# new-project.sh: start a new project from orca-kit.
#
# Creates <product>-planning from the template, puts your product description in it, sets up
# Spec Kit, creates the public GitHub repo with the kit's settings, adds it to Orca, walks you
# through the steps only you can do, and prints the first prompt for the planner.
#
#   ./new-project.sh                         asks for everything
#   ./new-project.sh --name notes --product ~/notes-product.md [--owner my-org] [--dir ~/projects]
#   ./new-project.sh ... --dry-run           show every step, change nothing
#   ./new-project.sh ... --local-only        build the repo locally, skip GitHub and Orca
#
# Code repos are not created here: the planner's bootstrap-repo skill creates them after you
# approve the plan.

set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
KIT_VERSION="$(cat "$KIT/VERSION")"

NAME=""; OWNER=""; PRODUCT_MD=""; BASE_DIR="$HOME/projects"; DRY=0; LOCAL=0; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2 ;;
    --owner) OWNER="$2"; shift 2 ;;
    --product) PRODUCT_MD="$2"; shift 2 ;;
    --dir) BASE_DIR="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --local-only) LOCAL=1; shift ;;
    --yes|-y) YES=1; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (try --help)"; exit 2 ;;
  esac
done

if [ -t 1 ]; then B=$'\033[1m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; D=$'\033[2m'; N=$'\033[0m'; else B=""; G=""; Y=""; R=""; D=""; N=""; fi
step() { printf "\n${B}%s${N}\n" "$1"; }
ok()   { printf "  ${G}✓${N} %s\n" "$1"; }
note() { printf "  ${Y}!${N} %s\n" "$1"; }
die()  { printf "  ${R}✗${N} %s\n" "$1"; exit 1; }
did()  { [ "$DRY" -eq 1 ] || ok "$1"; }   # success line for an action; silent in dry run (the [dry run] line says it)
run()  { # run "description" cmd args...  (prints and skips in dry run)
  local desc="$1"; shift
  if [ "$DRY" -eq 1 ]; then printf "  ${D}[dry run] %s: %s${N}\n" "$desc" "$*"; return 0; fi
  "$@"
}
ask() { # ask VAR "question" "default"   (with --yes, takes the default without asking)
  local var="$1" q="$2" def="${3:-}" a=""
  if [ "$YES" -eq 1 ] && [ -n "$def" ]; then eval "$var=\"\$def\""; return; fi
  if [ -n "$def" ]; then read -r -p "  $q [$def]: " a </dev/tty || true; else read -r -p "  $q: " a </dev/tty || true; fi
  eval "$var=\"\${a:-\$def}\""
}
confirm() { # confirm "question" -> 0 on yes
  [ "$YES" -eq 1 ] && return 0
  local a; read -r -p "  $1 [y/N] " a </dev/tty || return 1
  case "$a" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}
pause() { [ "$YES" -eq 1 ] || [ "$DRY" -eq 1 ] && return 0; read -r -p "    Press Enter when done (or type 'skip'): " _ </dev/tty || true; }
have() { command -v "$1" >/dev/null 2>&1; }

printf "${B}orca-kit %s: new project${N}\n" "$KIT_VERSION"
[ "$DRY" -eq 1 ] && note "dry run: nothing will be created or changed"
[ "$LOCAL" -eq 1 ] && note "local only: GitHub and Orca steps are skipped"

# ---------------------------------------------------------------- 1. checks
step "1. Checking tools"
have git || die "git not found. Run ./setup-machine.sh"
have rsync || die "rsync not found"
have perl || die "perl not found"
ok "git, rsync, perl"
if [ "$LOCAL" -eq 0 ]; then
  have gh || die "GitHub CLI not found. Run ./setup-machine.sh"
  gh auth status >/dev/null 2>&1 || die "gh is not signed in. Run: gh auth login"
  GH_USER="$(gh api user --jq .login)"
  ok "gh signed in as $GH_USER"
else
  GH_USER="$(git config --global user.name 2>/dev/null | tr ' ' '-' | tr 'A-Z' 'a-z')"; GH_USER="${GH_USER:-owner}"
fi
if have specify; then ok "specify (Spec Kit)"; HAVE_SPECIFY=1; else note "specify not found: Spec Kit setup will be skipped (install it, then run 'specify init --here --integration claude' in the repo)"; HAVE_SPECIFY=0; fi
if have orca; then ok "orca CLI"; HAVE_ORCA=1; else note "orca CLI not found: add the repo in the Orca app by hand"; HAVE_ORCA=0; fi
"$KIT/check-kit.sh" >/dev/null 2>&1 && ok "kit self-check passed" || die "kit self-check failed. Run ./check-kit.sh to see why"

# ---------------------------------------------------------------- 2. questions
step "2. Project details"
if [ -z "$NAME" ]; then ask NAME "Project name (lowercase, hyphens), e.g. notes-app"; fi
NAME="$(echo "$NAME" | tr 'A-Z' 'a-z' | tr ' _' '--')"
echo "$NAME" | grep -Eq '^[a-z][a-z0-9-]{1,38}[a-z0-9]$' || die "name must be 3-40 chars: lowercase letters, digits, hyphens"
if [ -z "$OWNER" ]; then
  if [ "$LOCAL" -eq 0 ]; then
    ORGS="$(gh api user/orgs --jq '.[].login' 2>/dev/null | tr '\n' ' ')"
    [ -n "$ORGS" ] && printf "  Your organizations: %s\n" "$ORGS"
  fi
  ask OWNER "GitHub owner (your user or an organization)" "$GH_USER"
fi
if [ -z "$PRODUCT_MD" ]; then ask PRODUCT_MD "Path to your product description (.md)"; fi
PRODUCT_MD="${PRODUCT_MD/#\~/$HOME}"
[ -f "$PRODUCT_MD" ] || die "product description not found: $PRODUCT_MD"
BASE_DIR="${BASE_DIR/#\~/$HOME}"
PROJECT_DIR="$BASE_DIR/$NAME"
REPO_DIR="$PROJECT_DIR/$NAME-planning"
REPO="$OWNER/$NAME-planning"

[ -e "$REPO_DIR" ] && die "$REPO_DIR already exists"
if [ "$LOCAL" -eq 0 ] && gh repo view "$REPO" >/dev/null 2>&1; then die "GitHub repo $REPO already exists"; fi

cat <<EOF

  Product:        $NAME
  Owner:          $OWNER   (CODEOWNERS: @$GH_USER)
  Description:    $PRODUCT_MD ($(wc -l < "$PRODUCT_MD" | tr -d ' ') lines)
  Planning repo:  $REPO_DIR
  GitHub:         $( [ "$LOCAL" -eq 1 ] && echo "skipped (local only)" || echo "https://github.com/$REPO (public)")
  Code repos:     later, folder $PROJECT_DIR/, created by the planner after you approve the plan
  Kit version:    $KIT_VERSION
EOF
echo
confirm "Create this project?" || { echo "  Cancelled. Nothing was changed."; exit 0; }

# ---------------------------------------------------------------- 3. build the repo locally
step "3. Building the planning repo"
run "create folder" mkdir -p "$REPO_DIR"
run "git init" git -C "$REPO_DIR" init -q -b main
# Spec Kit first, so the kit's own files win if both write the same path.
if [ "$HAVE_SPECIFY" -eq 1 ]; then
  if run "Spec Kit" bash -c "cd '$REPO_DIR' && specify init --here --integration claude --script sh --force --non-interactive"; then
    did "Spec Kit initialized"
  else
    note "specify init failed; run it later in the repo: specify init --here --integration claude"
  fi
fi
run "copy template" rsync -a --exclude '/README.md' "$KIT/template/" "$REPO_DIR/"
did "template copied"

subst() {
  export P="$NAME" O="$OWNER" U="$GH_USER" V="$KIT_VERSION"
  find "$REPO_DIR" -type f ! -path '*/.git/*' ! -path '*/.claude/skills/*' -print0 \
    | xargs -0 perl -pi -e 's/\{\{PRODUCT\}\}/$ENV{P}/g; s/\{\{OWNER\}\}/$ENV{O}/g; s/\{\{OWNER_USER\}\}/$ENV{U}/g; s/\{\{KIT_VERSION\}\}/$ENV{V}/g'
}
run "fill placeholders" subst
did "placeholders filled (product, owner, version)"

run "add product description" cp "$PRODUCT_MD" "$REPO_DIR/docs/product.md"
did "docs/product.md from your description"
if [ "$DRY" -eq 0 ]; then echo "$KIT_VERSION" > "$REPO_DIR/.kit-version"; fi
did ".kit-version = $KIT_VERSION"

run "first commit" bash -c "cd '$REPO_DIR' && git add -A && git commit -q -m 'chore: start $NAME from orca-kit $KIT_VERSION'"
did "first commit"

# ---------------------------------------------------------------- 4. GitHub
if [ "$LOCAL" -eq 0 ]; then
  step "4. GitHub"
  run "create repo" gh repo create "$REPO" --public --description "Planning repo for $NAME: product, specs, decisions" --source "$REPO_DIR" --push
  did "created https://github.com/$REPO and pushed"
  run "repo settings" bash "$REPO_DIR/scripts/repo-settings.sh" "$REPO" "$REPO_DIR/labels.yml" --planning
  if run "enable Pages" gh api -X POST "repos/$REPO/pages" -f build_type=workflow --silent; then
    did "GitHub Pages on (site builds on every push to main)"
    run "first site build" bash -c "gh workflow run docs.yml -R '$REPO' >/dev/null 2>&1" && did "first site build started" || true
  else
    note "could not enable Pages; turn it on in Settings → Pages → Source: GitHub Actions"
  fi
else
  step "4. GitHub (skipped)"
fi

# ---------------------------------------------------------------- 5. Orca
step "5. Orca"
if [ "$LOCAL" -eq 0 ] && [ "$HAVE_ORCA" -eq 1 ]; then
  if run "add to Orca" bash -c "orca repo add --path '$REPO_DIR' --json >/dev/null"; then did "added to Orca"; else note "could not add; in Orca use Add project → $REPO_DIR"; fi
else
  note "in Orca, add the project: $REPO_DIR"
fi

# ---------------------------------------------------------------- 6. your steps
step "6. Steps only you can do"
cat <<EOF
  a. In Orca, sign in (needed for the GitHub bot integration) and open the project
     $NAME-planning. Add the parent folder $PROJECT_DIR as a project group later, when code
     repos exist.
EOF
pause
cat <<EOF
  b. Keep the Mac awake for bots: System Settings → Battery → Options → "Prevent automatic
     sleeping on power adapter when the display is off".
EOF
pause
cat <<EOF
  c. Bots come later, in this order (specs in $NAME-planning/bots/):
       after the first merged issue      → digest
       after one or two issues by hand   → dev
       after a few dev-bot issues        → pickup
     Each: create it in Orca from its spec, then set its switch to "on" in kit.yml.
EOF

# ---------------------------------------------------------------- 7. next
step "7. Start planning"
cat <<EOF
  Open a Claude Code session in $NAME-planning (in Orca) and send:

  ${B}Read CLAUDE.md, kit.yml and docs/product.md. Then run /speckit-constitution, using
  docs/constitution-seed.md as the starting rules, and show me the result for approval.
  Stop after that.${N}

  After the constitution, the planner follows the phases in CLAUDE.md and stops at each
  approval point.
EOF
[ "$DRY" -eq 1 ] && printf "\n  ${Y}Dry run finished. Nothing was created.${N}\n"
exit 0
