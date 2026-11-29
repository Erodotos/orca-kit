#!/usr/bin/env bash
# check-kit.sh: verify that the kit itself is complete and well-formed.
# Run after unpacking a stage, after editing the template, or before tagging a release.
#
#   ./check-kit.sh
#
# Changes nothing. Exit code 0 means every check passed.

set -uo pipefail
cd "$(dirname "$0")"

if [ -t 1 ]; then G=$'\033[32m'; R=$'\033[31m'; Y=$'\033[33m'; B=$'\033[1m'; N=$'\033[0m'; else G=""; R=""; Y=""; B=""; N=""; fi
FAIL=0; WARN=0
ok()   { printf "  ${G}✓${N} %s\n" "$1"; }
bad()  { printf "  ${R}✗${N} %s\n" "$1"; FAIL=$((FAIL+1)); }
warn() { printf "  ${Y}!${N} %s\n" "$1"; WARN=$((WARN+1)); }

# ---------------------------------------------------------------- required files
# Every file the kit must contain. Add new files here as stages add them.
REQUIRED=(
  README.md CHANGELOG.md VERSION .gitignore
  setup-machine.sh new-project.sh vendor-skills.sh check-kit.sh skills.txt skills.lock
  docs/lessons.md docs/decisions/README.md
  docs/decisions/0001-kit-shape.md docs/decisions/0002-planning-with-spec-kit.md docs/decisions/0003-bots-in-v1.md
  profiles/generic/README.md
  template/README.md template/CLAUDE.md template/ONBOARDING.md template/kit.yml
  template/labels.yml template/mkdocs.yml
  template/docs/index.md template/docs/product.md template/docs/roadmap.md
  template/docs/architecture.md template/docs/api-contract.md template/docs/constitution-seed.md
  template/docs/decision-log.md template/docs/lessons.md
  template/docs/decisions/README.md template/docs/decisions/0000-template.md
  template/scripts/build-status.sh template/scripts/repo-settings.sh
  template/.github/workflows/docs.yml
  template/bots/README.md template/bots/digest.md template/bots/dev.md template/bots/pickup.md template/bots/ci-triage.md
  template/code-repo/CLAUDE.md template/code-repo/README.md template/code-repo/Makefile
  template/code-repo/.env.example template/code-repo/docs/decisions/README.md
  template/code-repo/.github/workflows/ci.yml template/code-repo/.github/pull_request_template.md
  template/code-repo/.github/CODEOWNERS
  template/code-repo/.github/ISSUE_TEMPLATE/agent-task.yml
  template/code-repo/.github/ISSUE_TEMPLATE/bug-report.yml
  template/code-repo/.github/ISSUE_TEMPLATE/config.yml
)
OWN_SKILLS_PLANNING=(write-adr tasks-to-issues bootstrap-repo)
OWN_SKILLS_CODE=(implement-issue)

printf "${B}orca-kit self-check${N} (version $(cat VERSION 2>/dev/null || echo '?'))\n\n"

printf "${B}Files${N}\n"
missing=0
for f in "${REQUIRED[@]}"; do
  [ -f "$f" ] || { bad "missing: $f"; missing=$((missing+1)); }
done
[ "$missing" -eq 0 ] && ok "all ${#REQUIRED[@]} required files present"
echo

# ---------------------------------------------------------------- scripts
printf "${B}Scripts${N}\n"
for s in setup-machine.sh new-project.sh vendor-skills.sh check-kit.sh template/scripts/*.sh; do
  [ -f "$s" ] || continue
  if ! bash -n "$s" 2>/dev/null; then bad "syntax error: $s"; continue; fi
  if [ -x "$s" ]; then ok "$s"; else warn "$s is not executable (run: chmod +x $s)"; fi
done
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -S error setup-machine.sh new-project.sh vendor-skills.sh check-kit.sh template/scripts/*.sh >/dev/null 2>&1; then
    ok "shellcheck: no errors"
  else
    warn "shellcheck reports errors (run: shellcheck -S error *.sh template/scripts/*.sh)"
  fi
fi
echo

# ---------------------------------------------------------------- Makefile
printf "${B}Makefile contract${N}\n"
MK=template/code-repo/Makefile
if [ -f "$MK" ]; then
  for t in install test lint run build; do
    grep -qE "^$t:" "$MK" && ok "target: $t" || bad "Makefile lacks target: $t"
  done
  if grep -qE '^ {2,}@' "$MK"; then bad "Makefile recipes use spaces instead of tabs"; else ok "recipes use tabs"; fi
fi
echo

# ---------------------------------------------------------------- YAML
printf "${B}YAML${N}\n"
yaml_check() { # yaml_check file -> 0 if it parses (placeholders substituted first)
  local tmp; tmp=$(mktemp)
  sed -e 's/{{[A-Z_]*}}/x/g' -e 's/!!python\/name:[^ ]*/x/' "$1" > "$tmp"
  if command -v ruby >/dev/null 2>&1; then
    ruby -ryaml -e 'YAML.safe_load(File.read(ARGV[0]), aliases: true)' "$tmp" 2>/dev/null; local r=$?
  elif python3 -c 'import yaml' 2>/dev/null; then
    python3 -c 'import sys,yaml; yaml.safe_load(open(sys.argv[1]))' "$tmp" 2>/dev/null; local r=$?
  else
    rm -f "$tmp"; return 2
  fi
  rm -f "$tmp"; return $r
}
YAMLS=$(find template -name '*.yml' -not -path '*/node_modules/*' | sort)
checked=0
for y in $YAMLS; do
  yaml_check "$y"; r=$?
  if [ $r -eq 2 ]; then warn "no YAML parser (ruby or python3 + pyyaml); skipped YAML checks"; break; fi
  [ $r -eq 0 ] && checked=$((checked+1)) || bad "YAML does not parse: $y"
done
[ $checked -gt 0 ] && ok "$checked YAML files parse"
echo

# ---------------------------------------------------------------- skills
printf "${B}Skills${N}\n"
check_skill_dir() { # check_skill_dir dir
  local d=$1 name f
  f="$d/SKILL.md"; name=$(basename "$d")
  if [ ! -f "$f" ]; then bad "no SKILL.md in $d"; return; fi
  head -1 "$f" | grep -q '^---$' || { bad "$f: missing frontmatter"; return; }
  grep -qE "^name: *$name *$" "$f" || bad "$f: 'name:' does not match folder '$name'"
  grep -qE '^description: *.{20,}' "$f" || bad "$f: missing or very short 'description:'"
}
for s in "${OWN_SKILLS_PLANNING[@]}"; do check_skill_dir "template/.claude/skills/$s"; done
for s in "${OWN_SKILLS_CODE[@]}"; do check_skill_dir "template/code-repo/.claude/skills/$s"; done
ok "own skills: ${OWN_SKILLS_PLANNING[*]} ${OWN_SKILLS_CODE[*]}"

lockfail=0
while read -r dest skill src; do
  case "$dest" in planning) dir=template/.claude/skills ;; code) dir=template/code-repo/.claude/skills ;; *) continue ;; esac
  if [ -f "$dir/$skill/SKILL.md" ]; then :; else bad "vendored skill missing: $dir/$skill (from $src)"; lockfail=1; fi
done < <(grep -vE '^\s*(#|$)' skills.lock 2>/dev/null)
[ $lockfail -eq 0 ] && ok "$(grep -cvE '^\s*(#|$)' skills.lock) vendored skills match skills.lock"

# every skill listed in skills.txt should be in skills.lock
while read -r dest src skill _; do
  grep -qE "^$dest +$skill " skills.lock || warn "$skill ($dest) is in skills.txt but not vendored; run ./vendor-skills.sh"
done < <(grep -vE '^\s*(#|$)' skills.txt)
echo

# ---------------------------------------------------------------- placeholders
printf "${B}Placeholders${N}\n"
KNOWN='PRODUCT|OWNER|OWNER_USER|KIT_VERSION|PART|PROFILE|CMD_INSTALL|CMD_TEST|CMD_LINT|CMD_RUN|CMD_BUILD'
unknown=$(grep -rhoE '\{\{[A-Z_]+\}\}' template --include='*' 2>/dev/null | sort -u | grep -vE "\{\{($KNOWN)\}\}" || true)
if [ -n "$unknown" ]; then bad "unknown placeholders: $(echo $unknown)"; else ok "only known placeholders used"; fi
echo

# ---------------------------------------------------------------- summary
printf "${B}Summary${N}\n"
if [ "$FAIL" -eq 0 ]; then
  printf "  ${G}All checks passed${N} (%d warning(s)).\n" "$WARN"; exit 0
else
  printf "  ${R}%d problem(s)${N}, %d warning(s).\n" "$FAIL" "$WARN"; exit 1
fi
