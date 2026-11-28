# Changelog

## 0.1.0 (in progress)
- Stage 1: kit skeleton, README, `setup-machine.sh`, kit ADRs 0001–0003, lessons log.
- Stage 2: template content. Planning repo: `CLAUDE.md`, `ONBOARDING.md`, `kit.yml`, docs skeleton,
  constitution seed, ADR index and template, labels, project site (MkDocs + Pages + status page).
  Code repo: `CLAUDE.md`, Makefile command contract, CI, PR and issue templates, CODEOWNERS.
- Stage 3: skills. Own: `write-adr`, `tasks-to-issues`, `bootstrap-repo` (planning),
  `implement-issue` (code). Reused, vendored with `vendor-skills.sh` at commits in `skills.lock`.
  `scripts/repo-settings.sh` for labels, secret scanning and branch protection (code repos: PRs
  only, CI required, enforced for admins; planning repo: no force pushes). Guardrail hook
  configured to allow branch pushes but block force pushes and pushes to main.
