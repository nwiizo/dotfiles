---
name: herdr
description: Use for explicitly requested Herdr configuration, plugins, client integrations, authorized pane or agent coordination, and orchestrator context handoffs.
---

# Herdr Workspaces

Use the installed binary's guidance: `rtk proxy herdr --help` for command groups
and `rtk proxy herdr --skill` before controlling panes or agents. Read the
relevant group's help for current syntax. Bare `herdr` attaches the TUI.
Ghostty starts Fish; enter Herdr when needed, without adding automatic attachment
to terminal or shell startup.

Neovim also exposes [herdr.nvim](https://github.com/nwiizo/herdr.nvim)
through `<C-g>` and `:Herdr` for the attention board and explicit agent
actions. Use that interface, the Herdr CLI, or existing Codex/Claude entrypoints
as appropriate; no single entrypoint is required.

For control, first check that `HERDR_ENV=1`. Use the caller's pane context or
identifiers returned by Herdr, preserve its working directory, and keep focus
with the user for background work. Outside Herdr, continue installation and
configuration work, but do not control another client's focused session.
Follow the current task's delegation authorization.

For pane/agent coordination, uncertain delivery, or lifecycle diagnosis, read
[operation contracts](references/operations.md). Distinguish an agent being
ready from its assigned work being complete. Use `home-herdr-operator` when a
separate Herdr operations role is explicitly requested; choosing this skill
does not itself launch that role or additional agents.

For authorized multi-agent development, read
[task coordination](references/task-coordination.md) for task IDs, isolated
writes, dependency handoffs, and verification of the integrated result.
For an explicitly requested human diff review, use the installed reviewr UI
described in the repository guide; it sends feedback only on the user's action.

When authorized to orchestrate Herdr agents, read the
[orchestrator handoff](references/orchestrator-handoff.md) at startup, establish
context telemetry, and check it at each monitoring/assignment checkpoint.
At 85% used (15% remaining), save the handoff, start one fresh successor, and
transfer ownership before it closes the verified predecessor workspace.
This handoff is preauthorized for that orchestration; retain its scope and
execution permissions. It is an agent-followed rule, not a background watcher.

The former macOS settings live in `archive/herdr/`. On remote machines, inspect and preserve the existing binary
owner and Fish path; do not add a package manager just to match local paths.
Use `rtk proxy bash archive/herdr/install-herdr.sh` from the dotfiles repository for
the selected plugins and Claude Code/Codex/Copilot integrations; `--integrations-only`
refreshes hooks without installing plugins. It preserves independently installed plugins.
Read the repository's [Herdr guide](../../../archive/herdr/README.md) when changing this setup.

Validate saved settings with `rtk proxy herdr config check`, inspect local
installation state with `rtk proxy herdr integration status` and
`rtk proxy herdr plugin list`, and keep logs, sessions, hooks, and plugin state
outside Git. New client sessions load updated hooks and skills.
