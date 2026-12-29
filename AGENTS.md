# Dotfiles Repository

Manage this Mac through repository sources and direct symlinks. Use the
[directory index](README.md#documentation-map) to find the affected tool and
read its README before editing. Keep settings, tests and guides together in
`config/<tool>/` and standalone notes and release history in `docs/`.
Edit the source here, never the installed copy under a client home or `~/.config`.
Edit `archive/` only on explicit request.

## Where to Edit

- For shell changes, follow the [Fish instructions](config/fish/AGENTS.md).
  Preserve standard command behavior and use visible abbreviations for
  incompatible replacements. Prefer maintained Rust tools for interactive use.
- For editor changes, follow the [Neovim instructions](config/nvim/AGENTS.md).
  Review tracked `lazy-lock.json` changes with the related configuration.
- Use Rex for terminal workspaces. Follow the [Rex guide](config/rex/README.md)
  when changing or verifying its configuration.
- Manage Homebrew packages in `Brewfile`. Keep Copilot CLI settings and
  approvals local to the machine.

## Agent Instructions

Edit project rules in the nearest `AGENTS.md`. Each project `CLAUDE.md` links
to it. Use ordinary Markdown links and say when to follow them. Keep Claude
imports in Claude-only files.

For client-wide preferences, edit [the shared instructions](.agents/instructions.md).
Both client entrypoints link there. Put task procedures in
`.agents/skills/<name>/SKILL.md`. Check shared behavior against same-named
Claude Markdown and Codex TOML personas in `.agents/agents/` and
`.agents/codex/agents/`.

For model changes, identify the [active entrypoint](.agents/README.md#model-guidance).
For prompt changes, follow the [Astra guidance](https://developers.openai.com/api/docs/guides/latest-model/gpt-6.3-astra.md#prompting-best-practices).
Keep local constraints and success criteria explicit. When comparing prompt
quality, hold the cases, model, reasoning effort and tools constant.

## Apply Changes

| Change | Action from the repository root |
|---|---|
| Existing linked file | Reload the owning app as needed. Relinking is unnecessary. |
| Added, removed or moved installation path | Run `rtk proxy ./scripts/link.sh` and check the destination. |
| Fish plugin manifest | Run `rtk proxy fish scripts/install-fish-plugins.fish`. |
| Requested environment setup | Run `rtk proxy ./scripts/bootstrap.sh` to install packages, link configs and install Fish plugins. |

## Verify the Result

Run the applicable checks from the repository root. For configuration changes,
use native validation and exercise the changed behavior, including lazy-loaded
integrations. Report any need for a new session, tab or window.

| Changed area | Required checks |
|---|---|
| Fish | `rtk proxy fish -n` on each changed `.fish` file and the [affected tests](config/fish/AGENTS.md#verify) |
| Neovim | `rtk proxy stylua --check config/nvim/lua`, `rtk proxy jq empty config/nvim/lazy-lock.json` and `rtk proxy nvim --headless '+lua print("nvim-config-ok")' +qa` |
| Neovim external-change merging | Also run `rtk proxy nvim --headless -u NONE -l config/nvim/tests/external_changes.lua` |
| Homebrew packages | `rtk proxy brew bundle check --file Brewfile` |
| Installation paths or link handling | `rtk proxy bash scripts/tests/link.sh` |
| Agent instructions, skills or personas | `rtk proxy ./scripts/audit-agent-config.sh` and the [client checks](.agents/README.md#validation) |
| Agent audit implementation | Also run `rtk proxy bash scripts/tests/audit-agent-config.sh` |
| Other apps | Follow the affected tool's README. |

## Protect Existing Work

- Use Git only. Do not install, invoke or recommend Jujutsu. Inspect `git status`
  and `git diff`, preserve user changes and stage only intended changes. Commit
  or push only on request and use concise conventional commits.
- Keep credentials, sessions, logs, caches, local settings and generated state
  out of Git. Run `rtk proxy git secrets --scan` before publishing agent or
  history-derived assets.
- Guard short aliases and defaults. Preserve the approved permission-bypass
  expansions for `c`, `cx` and `co` in `config/fish/config.fish`. Give other
  bypasses and destructive operations explicit names and verify their targets.
