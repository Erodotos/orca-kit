---
name: bootstrap-repo
description: Create and set up the code repos for a project after the owner approves the plan - create each GitHub repo, copy the kit's code-repo template, fill the Makefile, CI and CLAUDE.md for the chosen stack, scaffold a minimal working project, apply labels and protections, and add it to Orca and kit.yml. Use once per new code repo, normally in the first slice after the plan step.
---

# Bootstrap a code repo

Inputs: the approved plan (`specs/<feature>/plan.md`), Accepted ADRs for stack, profile and repo
layout, and `kit.yml` (product, owner). Template: this planning repo's `code-repo/` folder.

## 1. Confirm (stop here)
List for the owner, one row per repo, and wait for approval:

| Repo | Part | Stack | Profile | Visibility |
|---|---|---|---|---|
| `<owner>/<product>-api` | api | e.g. Python 3.12 + FastAPI | generic | public |

Creating repos is hard to undo. Do not continue without an explicit yes.

## 2. Create and fill each repo
Work in a sibling folder of the planning repo: `../<product>-<part>`.
```bash
gh repo create <owner>/<product>-<part> --public --description "<one line>"
mkdir ../<product>-<part> && cp -R code-repo/. ../<product>-<part>/
cd ../<product>-<part> && git init -b main
```
Then:
1. **Placeholders** in every copied file: `{{PRODUCT}}`, `{{OWNER}}`, `{{OWNER_USER}}`,
   `{{PART}}`, `{{PROFILE}}`, `{{KIT_VERSION}}` (from `kit.yml`).
2. **Scaffold** the smallest working project for the stack: one module, one passing test, the
   stack's lint config, and a stack `.gitignore` (always ignoring `.env`).
3. **Makefile:** replace each "not configured" recipe with the real command. Keep the five
   targets. Use `@true` with a comment for a target that does not apply (e.g. `build`).
4. **CLAUDE.md** Commands table: replace each `{{CMD_*}}` with the command the target runs.
5. **CI:** replace the step after `# kit:toolchain` with the stack's setup action, pinned to a
   major version (`actions/setup-python@v5`, `actions/setup-node@v4`, `actions/setup-go@v5`, ...).
6. Run `make install lint test` locally. All three must pass before continuing.

## 3. Push and protect
```bash
git add -A && git commit -m "chore: bootstrap from orca-kit <version>"
git remote add origin https://github.com/<owner>/<product>-<part>.git
git push -u origin main
bash ../<product>-planning/scripts/repo-settings.sh <owner>/<product>-<part>
```
`repo-settings.sh` applies `labels.yml`, turns on secret scanning and push protection, and
protects `main`: changes only through PRs, CI check `check` must pass, no force pushes, and the
rules apply to admins too, so an agent using your credentials cannot push to `main`. Wait for the first CI
run to go green: `gh run watch -R <owner>/<product>-<part>`.

## 4. Connect it
1. Add it to `kit.yml` under `repos:` as `- <owner>/<product>-<part>`.
2. Add it to Orca: `orca repo add --path "$(pwd)" --json`.
3. Add the component to `docs/architecture.md`.
4. Commit the planning repo: `chore: add <product>-<part>`.

## 5. First session in the new repo
Tell the owner to open a workspace in the new repo once and run:
- `/setup-matt-pocock-skills` with: issue tracker **GitHub**; docs in `docs/`; triage labels
  mapped as below (create `wontfix` if missing):

  | Their role | Our label |
  |---|---|
  | `needs-triage` | `kind:bug` |
  | `needs-info` | `needs-human` |
  | `ready-for-agent` | `ready-for-agent` |
  | `ready-for-human` | `needs-human` |
  | `wontfix` | `wontfix` |

- `/git-guardrails-claude-code`, project scope. Its default list blocks every `git push`, but dev
  agents must push their branches. Edit the installed hook's pattern list to:
  `"push --force"`, `"push -f"`, `"--force-with-lease"`, `"git push[^|;&]* main"`,
  `"reset --hard"`, `"git clean -f"`, `"git branch -D"`, `"git checkout \."`, `"git restore \."`.
  Branch protection on GitHub blocks pushes to `main` as a second layer.

Commit what they generate. The repo is then ready for `implement-issue`.
