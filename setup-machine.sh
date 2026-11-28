#!/usr/bin/env bash
# setup-machine.sh: check (and optionally install) everything orca-kit needs on this Mac.
#
#   ./setup-machine.sh            check only; changes nothing
#   ./setup-machine.sh --install  offer to install each missing tool, asking first
#
# Safe to run any number of times.

set -uo pipefail

INSTALL=0
case "${1:-}" in
  --install) INSTALL=1 ;;
  -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
  "") ;;
  *) echo "Unknown option: $1 (try --help)"; exit 2 ;;
esac

if [ -t 1 ]; then
  B=$'\033[1m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; N=$'\033[0m'
else
  B=""; G=""; Y=""; R=""; N=""
fi

ok()   { printf "  ${G}✓${N} %s\n" "$1"; }
warn() { printf "  ${Y}!${N} %s\n" "$1"; WARNINGS=$((WARNINGS+1)); }
bad()  { printf "  ${R}✗${N} %s\n" "$1"; MISSING=$((MISSING+1)); }
hint() { printf "      %s\n" "$1"; }
MISSING=0; WARNINGS=0

ask() { # ask "question" -> returns 0 on yes
  [ "$INSTALL" -eq 1 ] || return 1
  local reply
  read -r -p "      $1 [y/N] " reply </dev/tty || return 1
  [[ "$reply" =~ ^[Yy]$ ]]
}

have() { command -v "$1" >/dev/null 2>&1; }

brew_install() { # brew_install <formula> [--cask]
  if ! have brew; then hint "Homebrew is needed first."; return 1; fi
  if ask "Install $1 with Homebrew?"; then brew install "$@"; fi
}

printf "${B}orca-kit machine check${N}\n\n"

# ---------------------------------------------------------------- platform
printf "${B}Platform${N}\n"
if [ "$(uname -s)" = "Darwin" ]; then
  ok "macOS $(sw_vers -productVersion 2>/dev/null)"
else
  warn "Not macOS ($(uname -s)). The kit targets macOS; most checks still apply."
fi

if have brew; then
  ok "Homebrew $(brew --version 2>/dev/null | head -1 | awk '{print $2}')"
else
  bad "Homebrew not found"
  hint "Install from https://brew.sh, then run this script again."
fi
echo

# ---------------------------------------------------------------- git + GitHub
printf "${B}Git and GitHub${N}\n"
if have git; then
  ok "git $(git --version | awk '{print $3}')"
  if [ -z "$(git config --global user.name)" ] || [ -z "$(git config --global user.email)" ]; then
    warn "git user.name or user.email is not set"
    hint 'git config --global user.name "Your Name"'
    hint 'git config --global user.email "you@example.com"'
  else
    ok "git identity: $(git config --global user.name) <$(git config --global user.email)>"
  fi
else
  bad "git not found"; brew_install git
fi

if have gh; then
  ok "GitHub CLI $(gh --version | head -1 | awk '{print $3}')"
  if gh auth status >/dev/null 2>&1; then
    ok "gh is signed in as $(gh api user --jq .login 2>/dev/null || echo 'your account')"
    if ! gh auth status 2>&1 | grep -q "'repo'"; then
      warn "gh token may lack the 'repo' scope"
      hint "gh auth refresh -s repo,workflow"
    fi
  else
    bad "gh is not signed in"
    hint "gh auth login   (choose GitHub.com, HTTPS, and a browser login)"
  fi
else
  bad "GitHub CLI (gh) not found"; brew_install gh
fi
echo

# ---------------------------------------------------------------- runtimes
printf "${B}Runtimes${N}\n"
if have node; then
  ok "Node.js $(node --version)"
  have npx && ok "npx available (used for 'npx skills add')" || bad "npx not found"
else
  bad "Node.js not found (needed for 'npx skills add')"
  brew_install node
fi

if have uv; then
  ok "uv $(uv --version | awk '{print $2}')"
else
  bad "uv not found (needed to install Spec Kit)"
  brew_install uv
fi
echo

# ---------------------------------------------------------------- Spec Kit
printf "${B}Spec Kit${N}\n"
if have specify; then
  ok "specify CLI found ($(specify --version 2>/dev/null | head -1 || echo 'version unknown'))"
else
  bad "Spec Kit's specify CLI not found"
  hint "uv tool install specify-cli --from git+https://github.com/github/spec-kit.git"
  if have uv && ask "Install Spec Kit now with uv?"; then
    uv tool install specify-cli --from git+https://github.com/github/spec-kit.git
  fi
fi
echo

# ---------------------------------------------------------------- Claude Code
printf "${B}Claude Code${N}\n"
if have claude; then
  ok "Claude Code $(claude --version 2>/dev/null | head -1)"
  hint "Make sure you are signed in: run 'claude' once and follow the login prompt."
else
  bad "Claude Code (claude) not found"
  hint "Install it using the current instructions at https://docs.claude.com/en/docs/claude-code"
fi
echo

# ---------------------------------------------------------------- Orca
printf "${B}Orca${N}\n"
if [ -d "/Applications/Orca.app" ] || [ -d "$HOME/Applications/Orca.app" ]; then
  ok "Orca app installed"
else
  bad "Orca app not found in Applications"
  hint "Download from https://orca.dev/download"
fi
if have orca; then
  ok "orca CLI found"
  if orca status --json >/dev/null 2>&1; then
    ok "orca status responds (Orca is running)"
  else
    warn "orca status did not respond. Open the Orca app, then run this again."
  fi
else
  warn "orca CLI not on PATH"
  hint "Enable the command-line tool from Orca's settings, then open a new terminal."
fi
hint "Bots need you signed in to Orca (GitHub integration). Check this in the Orca app."
echo

# ---------------------------------------------------------------- staying awake
printf "${B}Bots and sleep${N}\n"
if have pmset; then
  SLEEP_AC=$(pmset -g custom 2>/dev/null | awk '/AC Power/{f=1} f&&/ sleep /{print $2; exit}')
  if [ "${SLEEP_AC:-}" = "0" ]; then
    ok "System sleep is off on power adapter (bots keep running)"
  else
    warn "The Mac sleeps on power adapter${SLEEP_AC:+ after ${SLEEP_AC} min}; bots pause while it sleeps"
    hint "System Settings → Battery → Options → 'Prevent automatic sleeping on power adapter"
    hint "when the display is off'. A closed lid still sleeps the Mac."
  fi
fi
echo

# ---------------------------------------------------------------- summary
printf "${B}Summary${N}\n"
if [ "$MISSING" -eq 0 ]; then
  printf "  ${G}Ready.${N} %d warning(s).\n" "$WARNINGS"
  exit 0
else
  printf "  ${R}%d item(s) missing${N}, %d warning(s).\n" "$MISSING" "$WARNINGS"
  [ "$INSTALL" -eq 0 ] && printf "  Run ${B}./setup-machine.sh --install${N} to install what can be installed.\n"
  exit 1
fi
