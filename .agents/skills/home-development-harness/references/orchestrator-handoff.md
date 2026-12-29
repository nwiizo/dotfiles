# Transfer ownership during orchestration

Use only during authorized orchestration. Follow the selected terminal's
procedure for its threshold, target identity, launch, receipt and cleanup.
The authorization covers one successor and the verified predecessor target.
Keep the original scope, permissions and publication policy. No extra workers.

## Measure context use

Check at startup, before assigning work, after reports or large reads and on
monitoring wakes. These are checkpoints. A response or long tool call can
cross a threshold between observations.

| Client | Live percentage used | Fallback for this client session only |
|---|---|---|
| Codex | Footer `Context N% left` means `100 - N` used | Under `${CODEX_HOME:-$HOME/.codex}/sessions/`, find the latest non-null `event_msg` with `payload.type = token_count`. Use `payload.info.last_token_usage.total_tokens` and `payload.info.model_context_window`. Exclude cumulative totals and avoid double-counting cached or reasoning tokens. |
| Claude Code | Status line `ctx N%` from `context_window.used_percentage` means `N` used | Under `~/.claude/projects/`, sum the latest assistant `message.usage` fields `input_tokens`, `cache_creation_input_tokens` and `cache_read_input_tokens`. Use the window reported for that session. |

Match session ID and machine before extracting only usage fields with `jq`.
For a known positive window use `100 * used / window`. Codex can reserve
baseline tokens in its UI. Record value, source and time. Discard pre-compaction
measurements. Rate limits and billing totals do not measure context.

If usage is unknown, save a provisional handoff, report the gap once, continue
authorized work and retry at checkpoints. A compaction or exhaustion warning
triggers immediate handoff. Finish a triggered transfer even if usage falls.

## Transfer ownership

1. Pause new assignments and implementation changes. Leave dispatched work
   running. On the successor's machine use `umask 077` and `mktemp -d` for a
   unique directory under the terminal's state path. Publish each file by
   renaming a temporary file in that directory. Exclude secrets, environment
   dumps and transcripts.
2. In `handoff.md` record the run ID, absolute paths to all three files, goal,
   acceptance criteria, current instructions and authorization, exclusions,
   deadline or budget, progress and evidence paths, revision and diff, rejected
   approaches and reasons, unresolved decisions, next action and usage reading.
   Include the terminal's identity and cleanup fields. For each worker include
   ownership, dependencies, last request, pending delivery, state and checks.
   Identify unrelated agents. Persist results from jobs and subagents that
   depend on the old client or keep the transfer pending.
3. Reconcile any existing successor before creating one. Choose a unique label
   matching `[a-z][a-z0-9_-]{0,31}`. Start a fresh conversation with the same
   client, model, provider, profile, permissions and relevant settings. Preserve
   the original, verified `c` or `cx` exception when used
   (`--dangerously-skip-permissions` or `--dangerously-bypass-approvals-and-sandbox`).
   Never introduce a bypass or put secrets in arguments. If equivalent startup is unavailable, keep
   the predecessor and report the missing setting.
4. Send the absolute handoff path and terminal procedure. The successor reads
   current project instructions and the record, verifies its identity and live
   roster, then writes `ready.md` with the run ID, verified IDs, accepted scope,
   workers and next action. Stay active without issuing assignments. Refresh
   the receipt for corrections until release. The predecessor verifies both
   receipt and live waiting turn, allowing at most 60 seconds per wait and
   3 minutes total. Correct a mismatch once within that budget. Reconcile
   uncertain delivery before retrying.
5. Only after a match, the predecessor writes `released.md` naming the run and
   both verified identities. Freeze the handoff. End predecessor work and
   tell the user where to continue. Only a matching release transfers ownership.
   The successor waits up to 5 minutes for release and predecessor state. If
   release never arrives, leave both targets intact and report the incomplete
   transfer. A timeout never permits closing a target.

On failed startup, blocked permissions or mismatched identity, retain the
predecessor and records. Before release, clean up only verified, unused
replacement resources from this run. After release, reconcile ownership before
any retry or rollback. Use the terminal-specific final checks before closing
anything. Keep private records outside Git for recovery.

Telemetry sources checked 2026-11-07 include the
[Codex implementation](https://github.com/openai/codex/blob/main/codex-rs/tui/src/token_usage.rs)
and [Claude status-line fields](https://code.claude.com/docs/en/statusline).
