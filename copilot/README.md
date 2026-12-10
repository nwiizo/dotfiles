# GitHub Copilot CLI

Notes for running GitHub Copilot CLI (`copilot`) beside Claude Code and Codex in this environment. Reviewed 2026-11-10 against Copilot CLI 1.0.107 (`copilot help config|permissions|environment|sandbox|limits`) and the [official best practices](https://docs.github.com/en/copilot/how-tos/copilot-cli/cli-best-practices). Re-check `copilot help <topic>` after upgrades; keys and defaults change often.

This directory documents settings; it installs nothing. Copilot keeps settings, approvals, and session state under `COPILOT_HOME` (default `~/.copilot`), and those files stay machine-local.

## What lives where

| Path | Owner | Track in Git? |
| --- | --- | --- |
| `~/.copilot/settings.json` | User settings (`/settings`, `copilot config`) | No. It holds the model choice and the Herdr hook, both machine-local |
| `~/.copilot/config.json` | Managed by the CLI (trusted folders, recent models) | No |
| `~/.copilot/permissions-config.json` | Saved per-location tool approvals | No |
| `~/.copilot/session-state/`, `session-store.db`, `logs/` | Sessions, history, logs | No |
| `~/.copilot/hooks/herdr-agent-state.sh` | Herdr installer ([herdr/README.md](../archive/herdr/README.md)) | No; the installer owns it |
| `.github/copilot/settings.json` / `settings.local.json` | Per-repository settings (`copilot config --repo/--local`) | Repository decides; never `.local` |

## Instructions and skills discovery

Copilot loads instructions from `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.claude/rules/**/*.md`, `.github/copilot-instructions.md`, and `.github/instructions/**/*.instructions.md` in the Git root and cwd, plus `~/.copilot/copilot-instructions.md`, `~/.copilot/instructions/**/*.instructions.md`, and directories in `COPILOT_CUSTOM_INSTRUCTIONS_DIRS`. Check what a session would load with `copilot instruction list`.

- Repository `AGENTS.md` files are read as-is, so shared repository guidance needs no Copilot-specific copy.
- Personal skills are discovered from `~/.agents/skills/` (and `~/.copilot/skills/`). `scripts/link.sh` already links `.agents/skills/*` there, so Copilot sees the same skills as Claude Code and Codex. Check with `copilot skill list`.
- Global preferences in `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` are **not** read by Copilot, and `~/.copilot/copilot-instructions.md` is currently absent. `.agents/CLAUDE.md` contains the Claude-only import `@RTK.md`, so do not link it verbatim. If shared global preferences are wanted, write a client-neutral file and link it there; that is not applied yet.
- Keep instructions short and non-conflicting. Copilot concatenates every matching source, so duplicated or contradictory rules across `AGENTS.md`, `CLAUDE.md`, and `.claude/rules` all reach the model.

## Recommended settings

Set them with `copilot config <key> <value>` or `/settings`, then confirm with `copilot config --list`.

| Key | Recommendation | Reason |
| --- | --- | --- |
| `defaultPermissionMode` | `manual` (default) | `assisted` is an LLM judgement, not a security boundary; `allow-all` equals `--yolo` |
| `notifications` + `terminalNotifications` | `true` when running outside Herdr | Ghostty receives OSC 777; Herdr uses its own notification path |
| `keepAlive` | `busy` for long unattended runs | Prevents sleep only while a turn runs |
| `worktreeBaseRef`, `worktreePathTemplate` | Set when using `/worktree` or `/fork worktree` | New worktrees start from a known ref and a predictable path |
| `includeCoAuthoredBy` | Keep `true` unless a repository forbids trailers | The agent adds the Copilot trailer to commits |
| `respectGitignore` | Keep `true` | Keeps generated and secret files out of the `@` picker |
| `autoUpdate` | Keep `true` | New versions apply at next launch or `/restart` |
| `logLevel` | Keep `default`; use `--log-level all` for one run | Debug logs grow quickly |

The Fish abbreviation `co` expands to `copilot --yolo` (tools, paths, and URLs all allowed), a user-approved exception like `c` and `cx`. Deny rules such as `--deny-tool='shell(git push)'` can still be appended per run.

Model choice (`model`, `effortLevel`, `planModel`, `subagents.agents.<name>`) stays a local preference, as with Claude Code and Codex.

## Permissions

- Deny rules win over allow rules, including `--allow-all-tools`.
- `shell(git:*)` matches by command stem and first-level subcommand: `--allow-tool='shell(git:*)' --deny-tool='shell(git push)'` allows Git except push.
- A relative `write(.env)` matches that name in any directory. Use absolute or `~/` paths to scope a rule to one file.
- URL rules are protocol-aware; `github.com` means `https://github.com` only.
- `--available-tools` / `--excluded-tools` hide tools from the model; `--allow-tool` / `--deny-tool` only change approval prompts.
- `/reset-allowed-tools` clears session and saved approvals for the location. Saved approvals live in `permissions-config.json` and can be broad (for example an unscoped `write` per repository); review them periodically.
- `COPILOT_ALLOW_ALL=true` also trusts the cwd and loads its hooks and MCP servers. Prefer explicit flags for scripts.

## Sandbox

Command sandboxing is off by default. `/sandbox enable` or `--sandbox` uses macOS Seatbelt (`sandbox-exec`) and limits shell commands to the cwd, PATH, temp, and profile directories with constrained network.

- Git and `gh` authenticate through a masking proxy; other credentials in the environment stay visible unless configured for masking.
- SSH to remote hosts, Unix sockets outside the allowed paths (for example the Herdr socket), and local daemons may fail inside the sandbox. Approve a per-command bypass for those instead of disabling the sandbox for the session.

## Non-interactive runs (`-p`)

Use `-p` for one-shot agents such as a Herdr investigator pane.

```sh
copilot -p "$(cat brief.md)" \
  --assisted-approval \
  --deny-tool='shell(git push)' \
  --max-ai-credits 60 \
  --no-ask-user \
  --share ./run.md
```

- `-p` starts with memory off; add `--enable-memory` when cross-session memory is wanted.
- `--max-ai-credits` is a soft cap (minimum 30) shared with subagents; one response can overshoot it.
- `--no-ask-user` prevents a scripted run from waiting on a form.
- `--share <path>` leaves a reviewable transcript.
- `--trust-folder` trusts the checkout's hooks and MCP servers for that run only.

## Herdr and multiplexers

- The Herdr installer adds a `SessionStart` hook in `~/.copilot/settings.json` that reports agent state; leave it under installer ownership.
- Copilot detects Herdr from the environment. Set `COPILOT_MULTIPLEXER=tmux` only when tmux runs nested inside a Herdr pane.
- When the user backgrounds a long shell command (`ctrl+x b`), the agent cannot read it in that turn and is notified on completion. Keep wait loops (for example Herdr input-idle checks) bounded to about two minutes, send only when the target is idle, and write the log line in the same command.

## Long sessions

- Context is compacted automatically; summaries are kept under `~/.copilot/session-state/<id>/checkpoints/` (`/session checkpoints`). Details dropped by compaction are not recoverable from the summary, so write designs, measurements, and handoffs to files early and reference their paths.
- `/context` shows token use; `/compact <focus>` compacts with a focus.
- Use `/new` or `/clear` between unrelated tasks; `/clear` also resets the AI-credit accounting window.
- `web_fetch` saves large pages to a temporary file. Read the full file before drawing conclusions from a summary.
- The session store (`/chronicle`) answers "what did I do before" questions without rereading old transcripts.

## Verification

```sh
copilot --version
copilot config --list
copilot instruction list      # from the repository being checked
copilot skill list
```

Settings changes apply to new sessions; `/restart` reloads the running CLI.
