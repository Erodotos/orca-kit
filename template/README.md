# template/

Copied into every new planning repo by `new-project.sh`. This README is not copied.

## Planning repo files
| Path | Purpose |
|---|---|
| `CLAUDE.md` | planner rules, phases and gates |
| `ONBOARDING.md` | how the project works, for people and agents |
| `kit.yml` | product, owner, code repos, parallel cap, review limit, bot switches |
| `docs/product.md` | replaced by your product description |
| `docs/constitution-seed.md` | input for `/speckit-constitution` (Definition of Done, secrets rule, …) |
| `docs/roadmap.md`, `architecture.md`, `api-contract.md` | filled in the plan step |
| `docs/decisions/` | ADR index and template |
| `docs/decision-log.md`, `docs/lessons.md` | small decisions, lessons |
| `docs/index.md`, `mkdocs.yml`, `.github/workflows/docs.yml`, `scripts/build-status.sh` | the project site on GitHub Pages, with a status page |
| `labels.yml` | labels applied to every repo of the project |
| `scripts/repo-settings.sh` | labels, secret scanning, branch protection (`--planning` for this repo) |
| `bots/` | bot specs (stage 4) |
| `.claude/skills/` | planner skills: `write-adr`, `tasks-to-issues`, `bootstrap-repo`, `research`, `handoff`, `orca-cli`, `orchestration` |

## code-repo/
Copied into each code repo by the `bootstrap-repo` skill, which also fills the Makefile and the
CI toolchain step for the chosen stack.

| Path | Purpose |
|---|---|
| `CLAUDE.md` | dev agent rules, commands, Definition of Done |
| `Makefile` | the command contract: install, test, lint, run, build |
| `.github/workflows/ci.yml` | runs `make install lint test` on every PR |
| `.github/pull_request_template.md` | PR body with `Closes #` and the checklist |
| `.github/ISSUE_TEMPLATE/` | task form, bug form; blank issues off |
| `.github/CODEOWNERS` | the owner reviews everything |
| `.claude/skills/` | dev skills: `implement-issue`, `tdd`, `diagnosing-bugs`, `pr`, `code-review`, `handoff`, `git-guardrails-claude-code`, `setup-matt-pocock-skills`, `orca-per-workspace-env` |
| `.env.example`, `docs/decisions/`, `README.md` | |

## Placeholders
Replaced when the files are copied.

| Token | Value |
|---|---|
| `{{PRODUCT}}` | project name, lowercase with hyphens |
| `{{OWNER}}` | GitHub user or organization that owns the repos |
| `{{OWNER_USER}}` | your GitHub username (for CODEOWNERS) |
| `{{KIT_VERSION}}` | orca-kit version used |
| `{{PART}}`, `{{PROFILE}}`, `{{CMD_*}}` | filled per code repo by `bootstrap-repo` |
