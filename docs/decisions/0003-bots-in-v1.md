# 0003: Bots and auto-pickup in v1, with caps

Status: Accepted (2026-11-28)

## Context
Orca bots can start work from GitHub mentions and schedules, handing code changes to workers in
separate worktrees. The repos are public and the Claude plan has usage limits.

## Decision
v1 includes a daily digest bot, a dev bot triggered by the owner's @-mention, an auto-pickup bot
and an optional CI triage bot. Auto-pickup is switched on only after a few mention-triggered
issues succeed, never runs more workers than the parallel cap (2–3 to start), and pauses while
more than 3 PRs await review. Only the owner can ask any bot. Bot specs live in `bots/` in the
planning repo so a bot can be recreated on another machine.

## Consequences
- The Mac must stay awake on power, or bots move to an always-on server later.
- Unattended work spends the usage budget; the cap and review limit bound it.
- Orchestration stays optional.
