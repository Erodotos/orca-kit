---
name: write-adr
description: Record an architecture or product decision as an ADR, or mark one Accepted or Superseded. Use when a choice with real trade-offs is made or proposed (stack, database, API style, auth, repo layout, a library that is hard to replace), when the owner approves or rejects a proposed ADR, or when someone asks to "record this decision" or "ADR this".
---

# Write an ADR

An ADR records one decision that is costly to reverse, with its context, the options and the
reasons. Small, easy-to-reverse choices are not ADRs: add one line to `docs/decision-log.md`
instead (date, decision, reason, where).

## 1. Choose where it lives
| The decision affects | Folder |
|---|---|
| The whole product, or more than one repo | planning repo `docs/decisions/` |
| One code repo only | that repo's `docs/decisions/` |
| The workflow itself (how agents and the owner work) | orca-kit `docs/decisions/`, tell the owner instead of writing it |

If a change in one repo would force a change in another, it belongs in the planning repo.

## 2. Check what exists
Read the folder's `README.md` index. If an Accepted ADR already covers this, do not write a
competing one: either follow it, or propose a new ADR that supersedes it (step 5).

## 3. Write it
1. Number = highest existing number + 1, four digits (`0007`).
2. File name: `NNNN-short-verb-phrase.md`, e.g. `0007-use-postgres.md`.
3. Copy the planning repo's `docs/decisions/0000-template.md`. Fill every section:
   - **Context**: the problem and constraints, in a few sentences.
   - **Options**: at least two real ones, each with pros and cons.
   - **Decision**: the choice and the main reason.
   - **Consequences**: what it commits us to and what it rules out.
4. Status line: `Status: Proposed (YYYY-MM-DD)` with today's date.
5. Add a row to the folder's `README.md` index: number with link, title, status, date.

Keep it under one page. Link sources (docs, benchmarks) instead of copying them.

## 4. Approval
Show the owner the ADR and ask for a decision. Do not treat a Proposed ADR as binding.
- Approved: change the status line to `Status: Accepted (YYYY-MM-DD)` and update the index.
- Rejected: change to `Status: Rejected (YYYY-MM-DD)` with one line saying why; keep the file.

## 5. Replacing an Accepted ADR
Accepted ADRs are never edited, except their status line.
1. Write a new ADR (steps 3–4) whose Context says what changed since the old one.
2. When the new one is Accepted, set the old one's status to
   `Status: Superseded by NNNN (YYYY-MM-DD)` and update both index rows.

## 6. Commit
Commit the ADR and the index together: `docs: ADR NNNN <title> (<status>)`.
