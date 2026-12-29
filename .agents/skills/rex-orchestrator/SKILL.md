---
name: rex-orchestrator
description: Coordinate explicitly authorized Claude Code or Codex agents in Rex panes. Verify targets, input, completion, and handoff to a successor. Also use for an authorized watcher.
---

# Coordinate work and transfer ownership in Rex

Follow the installed `rex` skill for terminal operations. A pane is a block,
and a tab is a window. Stay within the delegation granted for this task.
Start a watcher pane only at the user's request.

Orchestrators and watchers read the [handoff procedure](references/orchestrator-handoff.md)
at startup and measure context use. Check again at assignment and monitoring
checkpoints. Begin handoff at 80% used or an earlier warning. Transfer to one
successor before 85% and before compaction. The orchestration authorization
covers that transfer. Preserve scope and permissions. The watcher only signals
the orchestrator.

## Identify Panes and Agents

Rex 1.0.2-preview.2 had no agent registry when checked on 2026-12-19.
Recheck `rtk proxy rex api list` after upgrades. Replace `B` with the actual block ID.

| Need | Command | Check |
|---|---|---|
| Layout and IDs | `rtk proxy rex session inspect --json` | Each window's `layout` |
| Foreground process | `rtk proxy rex block call -b B process` | `pid`, `name`, and `cwd` under `.foreground` |
| State | `rtk proxy rex block call -b B program_status` | `state`, `app`, and `owner.pid` under `.records[]` |
| Session | `rtk proxy rex block call -b B program_resume_records` | The matching `argv`, such as `codex resume <id>`. It may be empty |
| Launch arguments | `rtk proxy ps -o args= -p PID` | Foreground PID and non-secret arguments |
| Composer and usage | `rtk proxy rex capture -b B --trim --unwrap \| rtk proxy tail -n 40` | Screen and footer |

- If `REX_BLOCK` is missing, follow ancestors with `rtk proxy ps -o ppid= -p PID`
  and match a foreground PID.
- If Rex is missing from PATH, check `"$REX_BIN_DIR/rex"` or
  `~/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex`.
- If Claude Code reports `operation not permitted` on the socket, use only
  execution methods already permitted for this session.

## Submit Input Safely

Create panes with `--focus=false`. Recheck the target ID, process, and screen
immediately before sending. Never send to your own pane. An empty Codex composer
shows `Ask Codex to do anything`. Claude Code shows a bare `❯` line. Preserve
human drafts and wait for the next checkpoint. Use
`rtk proxy rex send --submit -b B 'text'` only after confirming the composer is empty.

Codex displays `Messages to be submitted after next tool call` for queued
input. Reconcile uncertain delivery against the screen and history before retrying.

## Confirm completion

Monitor `working` agents. Inspect unexpected `blocked` or idle states before
sending input. Return unresolved decisions to the caller. A `done` record
marks the end of a turn. Check the response, owned diff, and required tests
before reporting completion. Only the successor may close the verified
predecessor pane after ownership transfers.
