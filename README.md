# orca-kit

A reusable setup for building any kind of software with [Orca](https://orca.dev) and Claude Code.

You describe a product and approve the decisions. Claude Code agents plan it with
[Spec Kit](https://github.com/github/spec-kit), turn the plan into GitHub issues, and build it
issue by issue in Orca workspaces. Everything they decide or produce lives in git, so the same
setup works for every project and can be handed to a team.

> Status: **v0.1, ready for a practice run.** Stages 1–5 are built; stage 6 is the practice run.
> See [Build status](#build-status).

## Quick start

```bash
# 1. Once per Mac: check (and optionally install) the tools the kit needs
./setup-machine.sh            # check only, changes nothing
./setup-machine.sh --install  # install what is missing, asking before each step

# 2. Per project: create the planning repo and walk through the setup
./new-project.sh --dry-run    # see every step first, changes nothing
./new-project.sh              # asks for name, owner and your product description

# Any time: check the kit itself is complete and well-formed (changes nothing)
./check-kit.sh
```

## How it works

| Kind of step | Examples | Handled by |
|---|---|---|
| The same every time | create the repo, copy the template, labels, branch protection, push protection, GitHub Pages, `specify init`, `orca repo add` | `new-project.sh` |
| Needs judgment | constitution, specs, plan, profile, scaffolding code repos | skills the planner agent runs |
| Only you can do it | sign in to Orca, create the bots, approve GitHub access, keep the Mac awake | a checklist `new-project.sh` walks you through |

The flow for every feature:

```
product.md → constitution ✋ → specify + clarify → plan + ADRs ✋ → tasks → issue list ✋
  → issues (ready-for-agent) → workspace per issue → implement + tests → PR, CI, review → merge ✋
  → next slice
```

✋ marks where you approve. Full design: see the plan site linked from `docs/`.

## Layout

```
orca-kit/
├── setup-machine.sh     once per Mac: checks and installs the tools
├── check-kit.sh         verifies the kit: files, scripts, Makefile, YAML, skills
├── vendor-skills.sh     copies the reused skills in skills.txt into the template
├── skills.txt           which reused skills go where (one skill per job)
├── skills.lock          exact source commit of each vendored skill
├── new-project.sh       per project: the main entry point
├── template/            copied into every new planning repo
│   └── code-repo/       copied into each code repo by bootstrap-repo
├── profiles/generic/    v1 ships one profile; more after real projects
├── docs/                the kit's own decisions and lessons
├── VERSION              stamped into every project as .kit-version
└── CHANGELOG.md
```

## Skills

| Skill | Where | Source |
|---|---|---|
| `write-adr`, `tasks-to-issues`, `bootstrap-repo` | planning repo | this kit |
| `implement-issue` | code repos | this kit |
| `research`, `handoff` | planning repo | [mattpocock/skills](https://github.com/mattpocock/skills) |
| `orca-cli`, `orchestration` | planning repo | [stablyai/orca](https://github.com/stablyai/orca) |
| `tdd`, `diagnosing-bugs`, `pr`, `code-review`, `handoff`, `git-guardrails-claude-code`, `setup-matt-pocock-skills` | code repos | mattpocock/skills |
| `orca-per-workspace-env` | code repos | stablyai/orca |
| Spec Kit commands | planning repo | installed per project by `specify init` |

Reused skills are copied in, not linked, at the commit recorded in `skills.lock`. To update them,
run `./vendor-skills.sh` and review the diff before committing.

## Requirements

- macOS with Homebrew
- [Orca](https://orca.dev/download), signed in (needed for the GitHub bot integration)
- Claude Code, signed in (Pro or higher)
- GitHub CLI (`gh`), signed in
- `uv` and Spec Kit's `specify` CLI
- Node.js (for `npx skills add`)

`setup-machine.sh` checks all of these.

## Versioning

`VERSION` follows semantic versioning. Every project created by the kit records the version it
was made from in `.kit-version`, so a future `upgrade` command can tell what changed.
Generic lessons from projects go into `docs/lessons.md` and, once proven, into the template as a
new version.

## Build status

| Stage | Contents | Status |
|---|---|---|
| 1 | Skeleton, README, `setup-machine.sh` | done |
| 2 | Template content: `CLAUDE.md` files, constitution skeleton, ADR template, issue and PR templates, labels, CI contract, docs site | done |
| 3 | Skills: `bootstrap-repo`, `implement-issue`, `write-adr`, `tasks-to-issues`, plus reused skills | done |
| 4 | Bot specs: digest, dev, auto-pickup, CI triage | done |
| 5 | `new-project.sh` and the human checklist | done |
| 6 | Practice run on a dummy project, fixes, tag v1.0 | next |
