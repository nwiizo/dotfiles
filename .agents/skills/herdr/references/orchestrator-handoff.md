# Orchestrator Handoff at 85%

For an authorized Claude Code or Codex orchestrator of Herdr agents, the local
rule authorizes one replacement orchestrator and closing the verified old
orchestrator space (the CLI calls it a workspace). Carry existing task authority
forward without asking again. It does not authorize extra workers, publication,
broader permissions, or changes to unrelated sessions.

Use the installed CLI help and [operation contracts](operations.md). Live
control requires `HERDR_ENV=1`; outside Herdr, prepare a handoff but do not
control another client's session. This is checkpoint-based behavior, not a hook
or daemon: it cannot interrupt a model response or long-running tool at exactly
85%.

## Establish and Check Context Telemetry

At orchestration startup, resolve your own pane with
`rtk proxy herdr pane current --current`, then inspect that returned ID with
`rtk proxy herdr agent get <pane-id>`. Record its client session ID
(`agent_session.value` when available), workspace, cwd, model, and effective
launch permissions. Use current resolved IDs after a pane move, not stale
inherited workspace IDs. Keep the same machine/session selector for all calls;
remote IDs and telemetry must be read on their own machine.

Check before assigning work, after agent reports or large reads, and on each
monitoring wake. Prefer the client's live context percentage; a Codex display
of **15% context left** means **85% used**. Rate limits and billing totals are
different measurements.

| Client | Fallback when a live percentage is unavailable |
|---|---|
| Codex | In this session's rollout, select the latest non-null `event_msg` / `payload.type = token_count`. Use `payload.info.last_token_usage.total_tokens` and `payload.info.model_context_window`. Do not use `total_token_usage` (cumulative) or add cached/reasoning tokens again. |
| Claude Code | Prefer status-line `context_window.used_percentage`. Otherwise use the latest assistant `message.usage`: `input_tokens + cache_creation_input_tokens + cache_read_input_tokens`, divided by the context window reported for that session. |

For raw counts, trigger at `100 * used / window >= 85`, with a positive known
window; record the value, source, and observation time. Codex's display can
reserve baseline tokens, so this raw ratio is a conservative fallback rather
than an exact reproduction of its rounded UI. Never guess a model's window.

Resolve transcripts by this session's ID, not the newest file across all
sessions. Codex rollouts, when present, live under
`${CODEX_HOME:-$HOME/.codex}/sessions/`; Claude transcripts under
`~/.claude/projects/`. Validate the matching session metadata and extract only
usage fields with existing CLIs such as `jq`. Storage/schema changes or missing
metadata mean unavailable telemetry, not 0% usage. After compaction, discard
older measurements until a fresh one arrives.

On the first unavailable measurement, save a provisional handoff and report the
missing telemetry once; continue authorized work and retry at checkpoints.
An explicit client warning about imminent compaction/exhaustion triggers an
early handoff. Once triggered, finish the transfer even if compaction lowers
usage; do not start another successor for the same transfer.

## Save the Handoff Outside Git

Stop new assignments and implementation changes; keep already-sent work running.
Create a unique run directory on the successor's machine:

```text
${XDG_STATE_HOME:-$HOME/.local/state}/herdr-orchestrator/<UTC timestamp>-<unique suffix>/
  handoff.md       predecessor's compact transfer record
  ready.md        successor's verified receipt
  released.md     predecessor's ownership release
```

Use `umask 077` and a collision-safe directory (`mktemp -d`); do not overwrite a
previous run. Publish complete records by writing a temporary file in that
directory and renaming it into place. Record only what is necessary, without
credentials, complete environment dumps, or copied transcripts:

- Goal, acceptance criteria, current user instructions and granted authority,
  publication policy, scope exclusions, deadline/budget if set, and current
  condition/decision/evidence files from `home-development-harness` when used.
- Run ID and absolute paths to these three files; machine/session selector;
  predecessor name, workspace, pane, client session ID, cwd/worktree, branch,
  client/model, and known non-secret launch options.
- A row per managed worker: name, machine/session, pane and client session ID,
  owned paths, task, last instruction, pending delivery, current state,
  dependencies, and required checks. Identify agents outside this roster.
- Verified results with revision/diff and evidence paths; rejected hypotheses
  and reasons; unresolved findings, user questions, and the next concrete action.
- Whether the old workspace is dedicated to this orchestrator, any other panes,
  linked worktrees, background jobs, and parent-owned subagents. Built-in client
  subagents cannot be assumed to survive or be adopted by a fresh session.
- Context observation and the intended successor's unique name and cleanup
  target. Only independently running Herdr workers are transferable as-is.

Before release, finish and persist any parent-owned subagent results that still
need the old client to coordinate them. If this is not possible, keep the
transfer pending rather than claiming the successor has adopted those agents.

## Start and Transfer to One Successor

1. Reconcile any successor already recorded for this run before creating one.
   Choose a unique live agent name matching `[a-z][a-z0-9_-]{0,31}`.
   In the same Herdr machine/session, create a dedicated workspace:
   `rtk proxy herdr workspace create --cwd <cwd> --label <name> --no-focus`.
   Read `.result.workspace.workspace_id` and `.result.root_pane.pane_id` from
   its response and add them to `handoff.md` before prompting.
2. Start the same client using
   `rtk proxy herdr agent start <name> --kind <client> --pane <new-pane> -- <options>`.
   Keep the model, provider/profile, effective permissions, and relevant config
   equivalent. Start a **fresh** conversation; do not resume/fork the exhausted
   context. Do not invent bypass flags or copy secrets into arguments. If the
   predecessor ran with the user-approved `c`/`cx` exception
   (`--dangerously-skip-permissions` or `--dangerously-bypass-approvals-and-sandbox`),
   start the successor the same way; see the Herdr README. If an
   equivalent launch cannot be established, retain the predecessor and report
   the missing setting.
3. Submit a short prompt containing the handoff's absolute path and this
   contract with `rtk proxy herdr agent prompt <name> <prompt>`. Do not wait
   synchronously for the successor's turn to finish: it will wait for release.
   Tell it to read current project instructions and `handoff.md`, verify its
   own IDs and the live worker roster, then write `ready.md` with the run ID,
   its pane/session/workspace IDs, accepted scope, workers, and next action.
   It must keep this turn active, wait for release, and not issue assignments.
   While waiting, reread any corrected handoff and update its receipt; freeze
   the accepted handoff once release has been written.
4. Inspect readiness and live identity with `agent get`/`agent read`. A ready
   terminal or successful prompt submission is insufficient. Use bounded waits
   of at most 60 seconds, with a total readiness budget of 3 minutes. On a
   mismatch, correct the record/request once within that budget. On uncertain
   delivery, reconcile before resending; do not create another replacement.
5. When the receipt matches and the same successor is still working in its
   waiting turn, write `released.md` naming this run and both verified
   identities. No further predecessor assignments or code changes are
   permitted. Tell the user the successor name/workspace and handoff path,
   then end the predecessor turn. Ownership now belongs to the successor.

On startup failure, blocked permissions, mismatched receipt, or timeout, keep
the old orchestrator. Have the successor wait without doing work; close only
the replacement resources created for this run after verifying they contain
no other work. Retain the handoff and report what failed. If release was already
written, reconcile ownership with the successor before any retry or rollback.

## Successor: Accept Ownership and Close the Predecessor

After writing `ready.md`, remain active and check release and predecessor state
with bounded waits. Allow up to 5 minutes; if release never arrives, leave both
workspaces intact, report the incomplete transfer, and do not take ownership.
Never close a workspace merely because a readiness or wait deadline expired.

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

Telemetry references (checked 2026-11-07):
[Codex token usage implementation](https://github.com/openai/codex/blob/main/codex-rs/tui/src/token_usage.rs),
[Claude status-line context fields](https://code.claude.com/docs/en/statusline).
