---
name: tasks-to-issues
description: Turn a feature's Spec Kit tasks.md into GitHub issues in the right code repos, with dependencies and labels, after the owner approves the list. Use after /speckit-tasks and /speckit-analyze, when the owner asks to "create the issues", or to sync new tasks of a feature to GitHub. Replaces Spec Kit's taskstoissues, which can only file issues in its own repo.
---

# Tasks to issues

Input: `specs/<feature>/tasks.md`, `specs/<feature>/spec.md`, and `kit.yml` (owner, code repos).
Output: a reviewed issue list in `specs/<feature>/issues.md`, then real issues.

Never create an issue in a repo that is not listed in `kit.yml`. Never create anything before the
owner approves the list in step 3.

## 1. Read the tasks
From `tasks.md` collect, for each task: its ID (`T001`), description, phase, user story (`[US1]`),
whether it can run in parallel (`[P]`), and which tasks it depends on (phase order counts: a task
depends on the tasks it needs from earlier phases).

## 2. Shape them into issues
- **Assign a repo** to each task from `kit.yml` `repos`, using the plan and file paths it names.
  If it is unclear, mark it `?` and ask in step 3.
- **One issue = one reviewable PR.** Merge tiny tasks that touch the same files into one issue;
  split a task that clearly spans repos into one issue per repo.
- **Dependencies:** for each issue, list the issues it is blocked by (same repo or another).
- **Title:** `[T001] <imperative summary>` (several IDs if merged: `[T003,T004] ...`).
- **Labels:** `kind:task`, `slice:<n>`, and `blocked` when it has open dependencies.

Write the draft to `specs/<feature>/issues.md`:

| # | Tasks | Repo | Title | Blocked by | Labels |
|---|---|---|---|---|---|

## 3. Owner approval (stop here)
Show the owner the table and ask them to remove, merge, reorder or reassign rows, and to confirm
whether the issues should be created with `ready-for-agent` now or later. Wait for an explicit yes.

## 4. Create the issues
1. Skip any row whose task IDs already appear in an issue title in that repo:
   `gh issue list -R <repo> --state all --search "[T001] in:title" --json number,title`.
2. Create issues in dependency order so blockers get numbers first:
   ```bash
   gh issue create -R <owner/repo> --title "[T001] ..." --label kind:task --label slice:1 \
     --body-file /tmp/issue-T001.md
   ```
   Body, matching the repo's task form:
   ```markdown
   ## Goal
   <one or two sentences>

   ## Spec
   https://github.com/<owner>/<product>-planning/blob/main/specs/<feature>/spec.md

   ## Acceptance criteria
   - [ ] <checkable statement; each becomes a test>

   ## Contract sections and ADRs
   <links, or "none">

   ## Dependencies
   blocked by <owner/repo>#<n>

   ## Definition of Done
   Tests added and passing, CI green, docs/ADRs updated if affected, PR closes this issue,
   no unrelated changes.
   ```
3. Add `ready-for-agent` only if the owner said so in step 3, and only to issues without open
   blockers. Blocked issues get `blocked` instead.
4. Record each issue URL in the `#` column of `specs/<feature>/issues.md` and commit:
   `docs: issues for <feature>`.

## 5. Report
Tell the owner how many issues were created per repo, which are ready, which are blocked, and
link the status page.
