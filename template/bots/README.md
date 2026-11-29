# Bots

Specs for this project's Orca bots. A bot lives on one computer, so these files are how a bot is
recreated on another machine or by a teammate. Each spec has the settings to choose in Orca and
an **Instructions** block to paste into the bot.

| Bot | Trigger | Can change things? | Turn on |
|---|---|---|---|
| [digest](digest.md) | weekday mornings | no, read-only | after the first issue is merged |
| [dev](dev.md) | your @-mention on an issue | yes: starts a worker that opens a PR | after the first one or two issues pass by hand |
| [pickup](pickup.md) | hourly | yes: starts workers on ready issues | after a few mention-triggered issues go well |
| [ci-triage](ci-triage.md) | failed checks on a PR | comments and one re-run only | optional |

## Creating a bot in Orca
1. Sidebar **Bots** → **+** → **New bot** → start from scratch.
2. Name, purpose and folder as the spec says. The folder is this planning repo.
3. Triggers as the spec says. Connect GitHub when asked (needs you signed in to Orca).
4. **Who can ask:** leave it as only you. Never add others while the repos are public.
5. Paste the spec's Instructions block.
6. Set the bot's switch in `kit.yml` to `on` and commit. Every bot checks its switch first and
   stops if it is `off`, so `kit.yml` is the one place to pause any bot.

Bots run on your Claude Code plan. Requests from GitHub wait up to a day if the Mac is asleep.
