# Herdr Operation Contracts

Checked against the installed Herdr 0.9.5 CLI, its bundled skill, and the
[official automation reference](https://herdr.dev/tui/docs/agent-automation/).
Recheck installed help when changing versions; website examples may target a
newer build.

## Establish the Target and Assignment

Before coordination, identify the session or machine, repository/cwd, intended
agent, permitted actions, and ownership supplied by the caller. A delegated task
needs its inputs, owned files, dependencies, and verification. Preserve the
caller's permission and model choices. Do not create a workforce simply because
Herdr is available.

For live CLI control, check `HERDR_ENV=1` and use the caller's context or observed
identifiers. If selecting a remote machine, keep the same selector throughout
discovery and later operations. Local installation and configuration do not
require entering another user's live pane.

Codex runs its shell commands without the pane's inherited `HERDR_*` variables,
although the Codex process itself has them (observed with codex-cli 0.167.0).
The local `~/.codex/config.toml` therefore sets `HERDR_ENV` and
`HERDR_SOCKET_PATH` under `[shell_environment_policy].set` for every Codex
session (user decision, 2026-11-09). Pane-specific values such as
`HERDR_PANE_ID` cannot be set globally, so a Codex agent targets others by live
agent name and does not use `--current`. Because a Codex outside Herdr also sees
`HERDR_ENV=1`, confirm the target with `herdr agent list` before controlling it.
The Herdr socket is outside a Codex workspace sandbox; run Herdr commands with
the escalation the session's approval policy provides. A running Codex reads the
setting only after a restart or `codex resume`.

Every coordinated pane carries a live agent name: start agents with
`herdr agent start <name> ...`, or apply `herdr agent rename <pane> <name>`, and
re-apply it after the agent restarts. An unnamed pane cannot be addressed by
name. An empty Claude Code composer shows a bare `❯` line; an empty Codex
composer shows the `Ask Codex to do anything` placeholder. Check that state
before `herdr agent prompt` so the text does not join a human's draft.

## Choose the Operation

| Need | Interface |
|---|---|
| Shell, build, test, or server process | `herdr pane` |
| A recognized coding agent | `herdr agent` |
| Human attention and editor context | herdr.nvim or an explicit terminal attach |

Allocate an available shell pane before starting an agent. Preserve cwd and
the user's focus; obtain new IDs from the response. Re-resolve the target after
moving a pane. A Herdr name labels a live agent; it does not select a Claude or
Codex persona. Inspect the chosen client's help before passing role arguments.

For a requested plugin UI, prefer `plugin pane open` with the observed
`--workspace`, `--target-pane`, and cwd instead of relying on focus. In 0.9.5,
`plugin action invoke` has no pane/workspace selector: use focused actions from
the intended user interface, not as an agent shortcut to another client's pane.

## Submission and Completion

Before submitting, inspect the target and confirm that it can accept input.
An existing turn may satisfy a lifecycle wait, so do not equate that wait with
completion of a newly queued assignment. Use bounded waits that leave room for
progress updates.

When a worker is already running, prefer a targeted `agent wait` with a bounded
timeout over repeated full rosters or scrollback reads. On each wake, reconcile
the relevant state and read output for changed/blocked agents. Metadata reported
through `pane report-metadata` is display-only; leave semantic agent states to
the native integration rather than reporting another agent as done.

On timeout, `agent_prompt_stalled`, or uncertain transport delivery, read current
state and recent output before retrying. Wait again for work already running;
do not repeat the prompt automatically. If blocked, inspect the actual dialog
and resolve only actions covered by existing authority. Return an unresolved
decision to the caller instead of using raw pane input to bypass it.

For apparent completion, inspect the response and assigned artifacts, review
owned diffs, and check the requested verification. An `idle`, `done`, or
`unknown` label is insufficient evidence. Report partial work and missing checks.

[Agent detection](https://herdr.dev/tui/docs/agents/#blocked-state) can miss an
unfamiliar setup or approval screen. Investigate unexpected idle states with
the installed `agent explain` and `agent read` commands before sending input.

## Persistence and herdr.nvim

[Detach preserves live processes; server restart does not](https://herdr.dev/tui/docs/session-state/).
Do not stop a shared server or close someone else's pane as routine cleanup.
Use an isolated test namespace for lifecycle experiments and clean up only
resources created by that experiment.

[herdr.nvim](https://github.com/nwiizo/herdr.nvim) presents Herdr state and
temporary output previews; it does not replace the runtime. Use its explicit
attach/prompt/start actions. Rehome saved conversations through the provider's
resume picker after the original client is stopped, rather than claiming to
adopt a running process. Keep previews and transcripts out of Git.
