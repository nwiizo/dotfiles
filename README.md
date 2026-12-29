# dotfiles

Personal dotfiles for macOS. Paste a prompt below into Claude Code or Codex,
or [run the scripts directly](#setup). See the [directory index](#documentation-map)
to find the settings for a tool.

## Setup prompts

### Set up a new Mac

Start with Git and Homebrew installed. [Japanese input](#japanese-input) is optional.

```text
Set up this Mac using https://github.com/nwiizo/dotfiles. Use the existing
checkout if available. Otherwise clone it into ~/ghq/github.com/nwiizo/dotfiles.

Read AGENTS.md and README.md at the repository root. Preserve local changes
and personal settings. Run ./scripts/bootstrap.sh and let it handle links
and backups. If a step fails, diagnose it and resume from that step.
Leave macOS preferences, input methods and account sign-ins to me.

Run brew bundle check --file Brewfile and ./scripts/audit-agent-config.sh.
Verify that Fish and Neovim start. Report in Japanese what worked, where
any backups were saved, and what still needs my attention.
```

### Relink an existing Mac

Use this after a checkout update moves or retires configuration files.

```text
Read AGENTS.md and README.md in this dotfiles checkout, then run
./scripts/link.sh from the repository root. Preserve local settings and
uncommitted changes. Skip package and plugin updates.

Verify that the Fish, Neovim and Rex links point into this checkout's
config/ directory. Run ./scripts/audit-agent-config.sh. Report the results,
any backup locations and any required reloads in Japanese.
```

## Documentation Map

Tool settings live in [config/](config/) with their tests and guides.
[scripts/](scripts/) installs and checks them. [docs/](docs/) holds operating
notes and release history. Client entrypoints stay at the repository root.
See [Linked Paths](#linked-paths) for the locations under your home directory.

| Area | Source or guide | What lives here |
| --- | --- | --- |
| Packages | [Brewfile](Brewfile) | Homebrew formulae and casks |
| Setup and validation | [scripts/](scripts/) | [Bootstrap](scripts/bootstrap.sh), [config links](scripts/link.sh), tool installers, and checks |
| macOS preferences | [docs/macos.md](docs/macos.md) | Opt-in settings and recovery. Edit [the defaults script](scripts/macos-defaults.sh) and apply it separately from bootstrap. |
| Fish | [config/fish/README.md](config/fish/README.md) | Shell settings in `config.fish`, early setup in `conf.d/`, commands in `functions/`, and Fisher plugins in `fish_plugins` |
| Neovim | [config/nvim/README.md](config/nvim/README.md) | LazyVim settings in `lua/config/` and plugin specs in `lua/plugins/`. See [keymaps](config/nvim/keymaps.md) and [maintenance](config/nvim/maintenance.md). |
| Rex | [config/rex/README.md](config/rex/README.md) | Pane and mode shortcuts, rexdiff and rex-fingers setup, and Japanese input settings |
| gpane | [config/gpane/config.yaml](config/gpane/config.yaml) | Ghostty workspace layouts and startup commands. Fish launches gpane through [its wrapper](config/fish/functions/gpane.fish). |
| Television | [config/television/README.md](config/television/README.md) | Picker settings in `config.toml` and channels in `cable/` |
| Git and GitHub CLI | [config/git/README.md](config/git/README.md), [config/gh/config.yml](config/gh/config.yml) | Git configuration and the `power_pull` helper in `config/git/`, GitHub CLI settings in `config/gh/` |
| bat and tealdeer | [config/bat/config](config/bat/config), [config/tealdeer/config.toml](config/tealdeer/config.toml) | Settings for each CLI |
| uv | [config/uv/.python-version](config/uv/.python-version) | Default Python version |
| Shared agent configuration | [.agents/README.md](.agents/README.md) | Client-wide instructions, skills, and agent definitions |
| Claude Code | [.claude/README.md](.claude/README.md) | Project links to shared agents and skills, plus local plugins in `.claude/plugins/` |
| Codex | [.codex/README.md](.codex/README.md) | Project link to agent definitions in `.agents/codex/agents/` |
| GitHub Copilot CLI | [docs/copilot.md](docs/copilot.md) | Usage notes. Settings, approvals, and sessions live on each machine. |
| Releases | [docs/releases/](docs/releases/) | Versioned release notes |
| Archive | [archive/README.md](archive/README.md) | Retired configurations and historical investigation records |

Read [`AGENTS.md`](AGENTS.md) for repository editing rules, apply commands, and
required checks. Edit that file directly: `CLAUDE.md` is a tracked relative
symlink to it, so Claude Code and Codex share the same project guidance.
Directory-specific instructions live in nested `AGENTS.md` files; read the
relevant guide before editing that area.

Personal preferences and reusable workflows live under `.agents/`. Keep detailed
tool documentation in each area's README and task procedures in skills. See
[agent installation](.agents/README.md#installation) for editing locations and
[validation](.agents/README.md#validation) for structural checks and client
discovery verification.

## Setup

Install Homebrew first, then run the [bootstrap script](scripts/bootstrap.sh).

```bash
cd ~/ghq/github.com/nwiizo/dotfiles
./scripts/bootstrap.sh
```

If a step fails, bootstrap prints the failed command and returns its exit code.
Fix the cause, rerun that command and continue with the remaining steps below.
For a partial setup, run the relevant step from the repository root.

| Step | Command |
| --- | --- |
| Homebrew packages | `brew bundle --file Brewfile` |
| Rust dependency checker | `cargo-binstall --no-confirm cargo-machete` |
| [Configuration links](#linked-paths) | `./scripts/link.sh` |
| [Rex plugins](config/rex/README.md#setup-on-macos) | `bash scripts/install-rex-plugins.sh` |
| [Aside CLI](#aside-cli) | `bash scripts/install-aside.sh` |
| [Fish plugins](config/fish/README.md#applying-and-checking-plugins) | `fish scripts/install-fish-plugins.fish` |

[macOS preferences](docs/macos.md) and Japanese input are separate, opt-in steps.

### Japanese input

This Mac uses **ひらがな（Mozkey）** for Japanese and **ABC** for Latin text.
To use the same setup on a new Mac, run `rtk proxy bash scripts/install-mozkey.sh`
after bootstrap. Follow the [macOS guide](docs/macos.md#japanese-input-on-the-local-mac)
to select the input source and check conversion in TextEdit and Rex.

### Rex

Install the Rex macOS app from [Superlogical](https://www.superlogical.com/rex). Bootstrap links the [Rex settings](config/rex/README.md) and installs the pinned review and copy plugins. In Rex, press `Ctrl+Q`, release it, then press an arrow to focus the neighboring pane.

### Aside CLI

The [`aside-browser` skill](.agents/skills/aside-browser/SKILL.md) is shared by
Claude Code and Codex through `scripts/link.sh`. It loads the current usage
instructions with `aside guide` before using Aside.

Aside CLI is installed from the [official installer](https://docs.aside.com/help/developers)
into `~/.aside/cli`, with the `aside` command in `~/.local/bin` (already on Fish's
PATH). `scripts/install-aside.sh` reuses an existing installation; run
`aside --update` to update it. Verify with `aside --version` and `aside --help`.
The browser app is separate. Credentials and browser data stay outside this repo.

Use natural-language prompts for browser tasks, `repl` for scripted page inspection,
screenshots and downloads, or `mcp` to expose browser tools to a compatible AI client:

```bash
aside "Summarize the current page in Japanese"
aside "Open localhost:3000 and check the page and links"
aside repl "const page = await openTab('https://example.com'); console.log(await page.title())"
aside mcp
```

Check sign-in separately with `aside account status`. If sign-in is required, run
`aside login --email you@example.com` with your email and approve the code in
Aside Settings > Account > Devices. Starting `aside mcp` alone does not configure
an AI client; that client's MCP settings must use command `aside` with args `["mcp"]`.

## Linked Paths

`scripts/link.sh` leaves correct links in place. If a path conflicts, it moves
the original under `~/.dotfiles-link-backups/pre-dotfiles-link-*` and prints
the backup directory. Look for the original there under its full path.
In directories shared with other installers, stale links are removed only
when both the name and destination match this checkout's installation pattern.

| Repo path | Target path |
| --- | --- |
| `config/fish/config.fish` | `~/.config/fish/config.fish` |
| `config/fish/conf.d/*.fish` | `~/.config/fish/conf.d/*.fish` |
| `config/fish/functions/*.fish` | `~/.config/fish/functions/*.fish` |
| `config/nvim/` | `~/.config/nvim` |
| `config/rex/init.lua`, `config/rex/prefix.lua`, `config/rex/navigation.lua`, `config/rex/rexdiff.lua` | Corresponding files under `~/.config/rex/` |
| `config/gpane/config.yaml` | `~/.config/gpane/config.yaml` |
| `config/bat/config` | `~/.config/bat/config` |
| `config/uv/.python-version` (default Python for uv) | `~/.config/uv/.python-version` |
| `config/television/config.toml`, `config/television/cable/*.toml` | `~/.config/television/config.toml`, `~/.config/television/cable/*.toml` |
| `config/tealdeer/config.toml` | `~/.config/tealdeer/config.toml` |
| `config/git/config` | `~/.config/git/config` |
| `config/gh/config.yml` | `~/.config/gh/config.yml` |
| `config/git/power_pull.sh` | `~/.local/bin/power_pull` |
| Homebrew Docker Compose plugin | `~/.docker/cli-plugins/docker-compose` |
| [`.agents/instructions.md`](.agents/instructions.md) via `.agents/CLAUDE.md` and `.agents/codex/AGENTS.md` | `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` |
| `.agents/RTK.md` | `~/.claude/RTK.md`, `~/.codex/RTK.md` |
| `.agents/claudeignore` | `~/.claude/.claudeignore` |
| `.agents/agents/` | `~/.claude/agents` |
| `.agents/skills/*` | `~/.claude/skills/*`, `~/.agents/skills/*` |
| `.agents/codex/agents/*.toml` | `~/.codex/agents/*.toml` |

`~/.agents` is reserved for cross-client assets. This repository currently publishes only Agent Skills there; Claude Code and Codex subagents, rules, and tool-specific documentation stay in their product-specific home directories.

Git tracks the project links `.claude/agents`, `.claude/skills`, `.codex/agents`,
and `CLAUDE.md -> AGENTS.md` as part of the checkout.

## Change Guide

After updating a checkout that had tool directories at the top level, run
`rtk proxy ./scripts/link.sh` once. It retargets the old managed links to
`config/`. Home directory paths and local settings stay in place.

Relink with `rtk proxy ./scripts/link.sh` when adding, moving or retiring
installed paths. Edits to an existing linked file are already visible on disk.

| Change | Apply |
| --- | --- |
| [Fish settings, functions or plugins](config/fish/README.md#how-edits-flow) | For plugin changes, run the [installer](#setup) first. Open a new shell or run `reload` in each affected pane. |
| [Television channels](config/television/README.md) | Open the picker again. |
| [Neovim](config/nvim/README.md#設定を変更する) | Restart Neovim. |
| Git, gh, bat or tealdeer | Run the command again. |
| [Rex shortcuts](config/rex/README.md#setup-on-macos) | Run `rex config check` and `rex config reload` in Rex. Inspect `rex keymap --json` for diagnostics. |
| Homebrew packages | Edit `Brewfile`. Apply the [bundle](#setup) for a full setup. |
| [Agent instructions and assets](.agents/README.md#installation) | Run `rtk proxy ./scripts/audit-agent-config.sh` and start a fresh client session. |

## Daily Workflow

### Fish

Use `repo` to choose a repository, `gwl` to inspect worktrees and
`wt switch <branch>` to enter one. See the [picker shortcuts](config/fish/README.md#interactive-selection),
[abbreviations](config/fish/config.fish) and [agent workflow](config/fish/README.md#agent-assisted-workflow).
The short forms `c`, `cx` and `co` bypass permission prompts. See
[accounts and entrypoints](config/fish/README.md#accounts-and-entrypoints) for their
expansions and the constrained alternatives.

### Neovim

Open a file in the agent's worktree and press `Space g R` to review changes.
From the diff, `Space g w` selects a worktree and `Space g W` selects a repository.
The Codex action menu (`<leader>om`) runs verification against saved files.
See the [review workflow](config/nvim/README.md#日常のレビュー), [keymaps](config/nvim/keymaps.md)
and [maintenance guide](config/nvim/maintenance.md).

### Terminals

[Rex](config/rex/README.md#shortcuts) is the active terminal. Previous settings for
Ghostty, Herdr and Warp are in the [archive](archive/README.md).

### Updates

Run `update_all` in Fish for sequential updates. Use `--parallel` for concurrent
jobs without prompts, `--with-mas` to include Mac App Store updates, or
`--no-codex` to keep failure logs without starting a repair session.
See `update_all --help` and the [failure guide](config/fish/README.md#updating-tools-and-handling-failures).

`tbls` uses Homebrew core because its old `k1low/tap` formula is deprecated.

Homebrew installs the TypeScript Pi coding agent as `pi`. For the Rust port,
install the [official release](https://github.com/yannelli/pi-rust/releases)
with `PI_INSTALL_DIR="$HOME/.local/share/pi-rust"` using the upstream installer,
then symlink `~/.local/share/pi-rust/pi` to `~/.local/bin/pi-rust`.

## Validation

Follow [required checks by area](AGENTS.md#verify-the-result). For changes to
the setup scripts, run the relevant offline checks from the repository root.

| Check | Command |
| --- | --- |
| Bash entrypoints, shared helpers and tests | `rtk proxy shellcheck -x scripts/*.sh scripts/lib/*.sh scripts/tests/*.sh` |
| Bootstrap failures, existing installs and release verification | `rtk proxy bash scripts/tests/installers.sh` |
| Backups, relinking and archive migration | `rtk proxy bash scripts/tests/link.sh` |
| Preference changes and undo on a temporary plist | `rtk proxy bash scripts/tests/macos-defaults.sh` |

See the [agent validation guide](.agents/README.md#validation) for client discovery.

For AI-history-derived changes, start with a bounded local aggregate from the installed Rust `nippo` CLI. Follow [`home-history-distill`](.agents/skills/home-history-distill/SKILL.md) for redaction and evidence review; do not commit raw logs.

```bash
rtk proxy nippo collect --days 7 --stats-only
```

For Fish, syntax-check each edited `.fish` file with `rtk proxy fish -n`.
The [Fish validation table](config/fish/AGENTS.md#verify) lists the matching startup,
prompt, completion and plugin tests.

For Neovim, follow [the required checks and isolated integration tests](config/nvim/maintenance.md#検証).
AI integration tests use a separate HOME and XDG directories, with installed
plugins referenced from the test environment. Loading plugins alone does not
verify their operations, provider authentication, or live AI requests.

## Local State

These files are intentionally not tracked:

- `~/.config/fish/fish_variables`
- `~/.config/fish/local.fish`
- shell history and Atuin databases
- terminal sessions, downloaded plugins, generated hooks and local preferences
- tool caches, runtime state, and secrets

## Troubleshooting

For a `libtiff`/`webp` dependency cycle, compare receipts with
`brew info --json=v2 libtiff webp` and check `brew linkage webp`. An older
`webp` 1.6.0 bottle linked to `libtiff`. If this matches the installed bottle
and the [formula](https://github.com/Homebrew/homebrew-core/blob/HEAD/Formula/w/webp.rb)
disables TIFF input, rebuild with `rtk proxy brew reinstall --build-from-source webp`
and verify with `rtk proxy brew bundle check --file Brewfile`.

```bash
exec fish
fish --profile-startup /tmp/fish.prof -c exit
nvim --startuptime /tmp/nvim.log
```

Inside Neovim:

```vim
:Lazy restore
:Mason
:checkhealth
:LspInfo
```
