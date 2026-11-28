# 0002: Spec Kit for planning

Status: Accepted (2026-11-28)

## Context
Projects start from a full product description. Agents need a structured path from description
to approved tasks, with the decisions written down.

## Options
- A. Custom planning prompts per role (PO, BA, designer agents).
- B. GitHub Spec Kit: constitution, specify, clarify, plan, tasks, analyze.

## Decision
B, installed only in the planning repo. The planner stops at `tasks`; `implement` is not used
there. Tasks become issues in the code repos through the kit's `tasks-to-issues` skill, because
Spec Kit's own `taskstoissues` only files issues in the repo matching its git remote.
PO, BA and designer are phases of one planner agent, not separate agents.

## Consequences
- Specs, plans and tasks are files in `specs/<feature>/`.
- Cross-cutting decisions still go in `docs/decisions/` as ADRs.
