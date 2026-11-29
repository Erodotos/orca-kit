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
- `check-kit.sh`: self-check for required files, script syntax, the Makefile contract, YAML,
  skill frontmatter, vendored skills against `skills.lock`, and placeholders.
- Stage 4: bot specs in `template/bots/` (digest, dev, pickup, ci-triage) with settings and
  paste-in instructions; every bot checks its switch in `kit.yml` first.
- Stage 5: `new-project.sh`: checks tools, asks for name, owner and product description, builds
  the planning repo (Spec Kit, template, placeholders, `.kit-version`), creates the public GitHub
  repo with labels, secret scanning, protection and Pages, adds it to Orca, walks through the
  owner's steps and prints the first planner prompt. `--dry-run`, `--local-only`, `--yes`.
- Fix: Spec Kit 1.4+ support. `specify init` uses `--integration claude --non-interactive` (`--ai`
  and `--no-git` were removed), and the template calls Spec Kit commands by their skill names
  (`/speckit-constitution`, not `/speckit.constitution`). Dry runs no longer print success lines
  for skipped actions, and now show the Pages build and Orca steps.
