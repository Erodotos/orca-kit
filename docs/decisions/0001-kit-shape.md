# 0001: A kit repo with scripts, template and skills

Status: Accepted (2026-11-28)

## Context
New projects should start the same way every time, for any kind of software, and the setup must
be transferable to other people later. Some setup steps are mechanical, some need judgment, and
some only a human can do.

## Options
- A. A written checklist followed by hand.
- B. A GitHub template repository only.
- C. A kit repo: scripts for mechanical steps, a template folder, skills for judgment steps, and a
  guided checklist for human-only steps.

## Decision
C. Mechanical steps are scripted so they are repeatable; judgment steps are skills the planner
agent runs; human-only steps are a checklist the script walks through. The template folder is
copied (not GitHub's "template repository" feature) so each project records `.kit-version`.

## Consequences
- The kit itself is versioned and improved from lessons.
- A future `upgrade` command can compare `.kit-version` with the kit.
- Everything that defines the workflow lives in git, not on one machine.
