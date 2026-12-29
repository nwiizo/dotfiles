# Rex handoff at 80%

At startup and on receipt, read the [shared handoff procedure](../../home-development-harness/references/orchestrator-handoff.md)
for measurement, authorization, records, timeouts and ownership transfer.
Use [Rex pane identification](../SKILL.md#identify-panes-and-agents) to resolve
your own block. Refresh IDs after a move.

## Identify the session and trigger

Start at **80% used** (Codex `20% left`) or an earlier client warning.
Transfer ownership before 85% and before compaction.

A watcher pane that the user authorized applies the same thresholds to the
orchestrator's footer. Polling can miss a fast rise, so shorten the interval as
usage climbs, for example to every 3 to 5 minutes from 60% used. At the trigger,
it submits one short request that names this file's absolute path, following
[safe input](../SKILL.md#submit-input-safely). The orchestrator performs the
transfer. The watcher never creates the successor or closes panes. If a human
draft keeps the composer occupied, the watcher reports to the user instead.

Use `${XDG_STATE_HOME:-$HOME/.local/state}/rex-orchestrator/<UTC timestamp>-<unique suffix>/`.
Add these details to the shared record before launching the successor.

- Rex session, predecessor block ID, window ID, foreground PID, client and
  session ID from `program_resume_records` when available, cwd/worktree, branch,
  model from the footer and full non-secret launch arguments.
- Queued user messages and any unsent composer draft from a capture. Preserve
  the wording, exclude credentials and distinguish unsent text from submitted
  instructions. Leave the original draft intact.
- Worker block IDs, clients, session IDs and reporting addresses, usually the
  predecessor block ID. Include the intended successor label.
- Parent-owned subagents and Codex background terminals (footer
  `N background terminal running`, `/ps`). They end when the pane closes.

## Start and verify one successor

Start the equivalent fresh client beside the predecessor without taking focus.
Pass the handoff path and this procedure in the initial prompt argument so
nothing is typed into a starting interface. For Codex use the following form,
substituting Claude Code and its original options for a Claude predecessor.

```sh
rtk proxy rex split -b "$pred_block" --split=right --focus=false -c "$cwd" \
  --label "$name" --json -- codex <same options> "$prompt"
```

Add the returned `.block_ids[0]` to `handoff.md` at once. The client is the
pane's program, so the pane closes when it exits. The successor independently
verifies its block ID and PID and includes both, its session ID when known and
pending user input in `ready.md`. Check the receipt against a `working` record
owned by that PID in `program_status` and a capture of its output. Follow the
shared release conditions. On release tell the user the successor block ID,
label, handoff path and where to send new instructions.

## Successor cleanup

After a matching `released.md` arrives, require the recorded predecessor block to
show the same foreground PID, and the same client session ID when one was
recorded, with `program_status` state `done`. This lets its final message
finish. `working`, `blocked`, a missing record, or a different PID does not
authorize closing whatever now occupies that block. If the state does not settle
within the budget, retain the pane and report cleanup pending; the released work
can continue meanwhile.

Immediately before cleanup, re-read `rex session inspect --json` and the
predecessor block's `process` and `program_status`. Confirm the target is the
predecessor, not this successor or a worker. Closing a pane also terminates its
process, so defer cleanup while background terminals or subagents still depend
on it.

- Close only the verified predecessor block with `rex block close <pred-block>`.
  Rex then gives its space and focus to the neighboring pane; in a test on
  2026-12-19 that was the successor beside it.
- Never close the window or session that holds workers, kill processes, stop
  the Rex server, or delete worktrees, repository files, or client transcripts to
  force cleanup. On a close error, inspect live state before retrying; the close
  may already have succeeded.

Then send each worker that reported to the predecessor a routing update with
the successor's full block ID, following safe input. This changes where it
reports, not what it does. Reconcile worker progress, continue from existing
results without duplicating in-flight instructions, and apply this rule again at
the next 80%. Keep the handoff files outside Git for recovery.
