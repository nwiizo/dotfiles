# Herdr handoff at 85%

At startup and on receipt, read the [shared handoff procedure](../../../../../.agents/skills/home-development-harness/references/orchestrator-handoff.md)
for measurement, authorization, records, timeouts and ownership transfer.
Use installed CLI help and the [operation contracts](operations.md).
Outside the caller's Herdr session, prepare records only.

## Identify the session and trigger

Check `HERDR_ENV=1` and verify the caller's actual session. With inherited
pane context, resolve the current pane with `rtk proxy herdr pane current --current`.
Without it, match the caller's live agent name using `rtk proxy herdr agent list`.
Confirm with `rtk proxy herdr agent get <pane-id>`. If ambiguous, leave panes
untouched. Keep the same machine and session selector for every operation,
refresh IDs after a move and measure remote usage on the target machine.

Start the transfer at **85% used** (Codex `15% left`) or an earlier client warning.
Use `${XDG_STATE_HOME:-$HOME/.local/state}/herdr-orchestrator/<UTC timestamp>-<unique suffix>/`.
Add these details to the shared record before launching the successor.

- Machine and session, predecessor name, workspace, pane, client session ID
  (`agent_session.value` when available), cwd/worktree, branch, model, non-secret
  launch options and effective permissions.
- Worker names, machines, sessions, panes and client session IDs. Only independently
  running Herdr workers can transfer as-is.
- Proposed successor name and cleanup target. Identify shared tabs or panes,
  linked worktrees, background jobs and parent-owned subagents.

## Start and verify one successor

1. In the same machine and session create a dedicated workspace with
   `rtk proxy herdr workspace create --cwd <cwd> --label <name> --no-focus`.
   Add `.result.workspace.workspace_id` and `.result.root_pane.pane_id`
   to `handoff.md` before prompting.
2. Start the equivalent fresh client with
   `rtk proxy herdr agent start <name> --kind <client> --pane <new-pane> -- <options>`.
   Send the handoff path and this procedure with
   `rtk proxy herdr agent prompt <name> <prompt>`. The successor waits for
   release, so do not wait synchronously for the end of its turn.
3. Check the pane, session and workspace IDs in `ready.md` against live
   `agent get` and `agent read`. Follow the shared release conditions.
   On release tell the user the successor name, workspace and handoff path.

## Successor cleanup

After a matching `released.md` arrives, require the recorded predecessor's
same pane **and client session ID** to be `idle` or `done`. This lets its final
message finish. `blocked`, `unknown`, or disappeared/replaced identity does not
authorize closing whatever now occupies that pane. If identity is unavailable
or state does not settle within the budget, retain it and report cleanup pending.
The successor can continue the released work without deleting that workspace.

Immediately before cleanup, re-read `agent get`, `workspace get`, and
`pane list --workspace <old-id>` using the recorded selector. Confirm the target
is the predecessor, not this successor or a worker, and check **all** tabs/panes.

Closing a pane also terminates its process. Defer all cleanup while jobs or
client subagents still depend on that predecessor process.

- If the workspace contains only the predecessor's pane, has no unrelated jobs
  or parent-owned subagents, and is not a linked-worktree workspace/group, run
  `rtk proxy herdr workspace close <old-id>`.
- If it shares a workspace with other work, close only that verified pane with
  `rtk proxy herdr pane close <old-pane-id>` when doing so preserves the rest.
  Otherwise keep the workspace and report why cleanup is pending.
- Never add `--group`, stop the server/session, delete worktrees/repository
  files or client transcripts, or kill processes to force cleanup. On a close
  error, inspect live state before retrying; it may already have succeeded.

Reconcile worker progress again, continue from existing results without
duplicating in-flight instructions, and apply this same rule at the next 85%.
Keep the handoff files outside Git for recovery.
