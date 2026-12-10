# dotfiles

Personal macOS development environment. Homebrew owns most binaries; Aside CLI uses its official installer. This repo owns config files through direct symlinks.

## Start Here

This repo has three responsibilities:

1. Install binaries with Homebrew via `Brewfile`, and Aside CLI with its official installer.
2. Keep app and CLI config in repo-owned source files.
3. Link those source files into macOS config locations.

For a new machine:

```bash
cd ~/ghq/github.com/nwiizo/dotfiles
./scripts/bootstrap.sh
```

For an existing machine, edit the source and reload the owning app. Run `rtk proxy ./scripts/link.sh` only when installation paths change, and run the Fish plugin installer or Homebrew bundle only when that layer changes.

## Documentation Map

Use this index to find the source for each tool. [Linked Paths](#linked-paths) lists the corresponding locations under your home directory.

| Area | Source or guide | What lives here |
| --- | --- | --- |
| Packages | [Brewfile](Brewfile) | Homebrew formulae and casks |
| Setup and validation | [scripts/](scripts/) | [Bootstrap](scripts/bootstrap.sh), [config links](scripts/link.sh), tool installers, and checks |
| macOS preferences | [macos/README.md](macos/README.md) | Opt-in settings and recovery. Edit [the defaults script](scripts/macos-defaults.sh) and apply it separately from bootstrap. |
| Fish | [fish/README.md](fish/README.md) | Shell settings in `config.fish`, early setup in `conf.d/`, commands in `functions/`, and Fisher plugins in `fish_plugins` |
| Neovim | [nvim/README.md](nvim/README.md) | LazyVim settings in `lua/config/` and plugin specs in `lua/plugins/`. See [keymaps](nvim/keymaps.md) and [maintenance](nvim/maintenance.md). |
| Rex | [rex/README.md](rex/README.md) | Pane and mode shortcuts, rexdiff and rex-fingers setup, and Japanese input settings |
| gpane | [gpane/config.yaml](gpane/config.yaml) | Ghostty workspace layouts and startup commands. Fish launches gpane through [its wrapper](fish/functions/gpane.fish). |
| Television | [television/README.md](television/README.md) | Picker settings in `config.toml` and channels in `cable/` |
| Git and GitHub CLI | [git/README.md](git/README.md), [gh/config.yml](gh/config.yml) | Git configuration and the `power_pull` helper in `git/`, GitHub CLI settings in `gh/` |
| bat and tealdeer | [bat/config](bat/config), [tealdeer/config.toml](tealdeer/config.toml) | Settings for each CLI |
| Shared agent configuration | [.agents/README.md](.agents/README.md) | Client-wide instructions, skills, and agent definitions |
| Claude Code | [.claude/README.md](.claude/README.md) | Project links to shared agents and skills, plus local plugins in `.claude/plugins/` |
| Codex | [.codex/README.md](.codex/README.md) | Project link to agent definitions in `.agents/codex/agents/` |
| GitHub Copilot CLI | [copilot/README.md](copilot/README.md) | Usage notes. Settings, approvals, and sessions live on each machine. |
| Releases | [releases/](releases/) | Versioned release notes |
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

Bootstrap a new machine after installing Homebrew:

```bash
cd ~/ghq/github.com/nwiizo/dotfiles
./scripts/bootstrap.sh
```

The bootstrap script runs:

```bash
brew bundle --file Brewfile
cargo-binstall --no-confirm cargo-machete
./scripts/link.sh
bash scripts/install-rex-plugins.sh
bash scripts/install-aside.sh
fish scripts/install-fish-plugins.fish
```

Run individual steps when you only need one layer:

```bash
brew bundle --file Brewfile
cargo-binstall --no-confirm cargo-machete
./scripts/link.sh
bash scripts/install-rex-plugins.sh
bash scripts/install-aside.sh
fish scripts/install-fish-plugins.fish
```

### Japanese input

For Japanese input on a new Mac, run `rtk proxy bash scripts/install-mozkey.sh`
after bootstrap. Then follow the [input source setup and typing check](macos/README.md#japanese-input-on-the-local-mac).

### Rex

Install the Rex macOS app from [Superlogical](https://www.superlogical.com/rex). Bootstrap links the [Rex settings](rex/README.md) and installs the pinned review and copy plugins. In Rex, press `Ctrl+Q`, release it, then press an arrow to focus the neighboring pane.

### Aside CLI

The primary browser has moved from Arc to Aside.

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

`scripts/link.sh` leaves already-correct links untouched and backs up any conflicting path, including an unrelated symlink, under `~/.dotfiles-link-backups/pre-dotfiles-link-*` before linking.

| Repo path | Target path |
| --- | --- |
| `fish/config.fish` | `~/.config/fish/config.fish` |
| `fish/conf.d/*.fish` | `~/.config/fish/conf.d/*.fish` |
| `fish/functions/*.fish` | `~/.config/fish/functions/*.fish` |
| `nvim/` | `~/.config/nvim` |
| `rex/init.lua`, `rex/prefix.lua`, `rex/navigation.lua`, `rex/rexdiff.lua` | Corresponding files under `~/.config/rex/` |
| `gpane/config.yaml` | `~/.config/gpane/config.yaml` |
| `bat/config` | `~/.config/bat/config` |
| `uv/.python-version` (default Python for uv) | `~/.config/uv/.python-version` |
| `television/config.toml`, `television/cable/*.toml` | `~/.config/television/config.toml`, `~/.config/television/cable/*.toml` |
| `tealdeer/config.toml` | `~/.config/tealdeer/config.toml` |
| `git/config` | `~/.config/git/config` |
| `gh/config.yml` | `~/.config/gh/config.yml` |
| `git/power_pull.sh` | `~/.local/bin/power_pull` |
| Homebrew Docker Compose plugin | `~/.docker/cli-plugins/docker-compose` |
| `.agents/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `.agents/RTK.md` | `~/.claude/RTK.md`, `~/.codex/RTK.md` |
| `.agents/claudeignore` | `~/.claude/.claudeignore` |
| `.agents/agents/` | `~/.claude/agents` |
| `.agents/skills/*` | `~/.claude/skills/*`, `~/.agents/skills/*` |
| `.agents/codex/AGENTS.md` | `~/.codex/AGENTS.md` |
| `.agents/codex/agents/*.toml` | `~/.codex/agents/*.toml` |

`~/.agents` is reserved for cross-client assets. This repository currently publishes only Agent Skills there; Claude Code and Codex subagents, rules, and tool-specific documentation stay in their product-specific home directories.

Git tracks the project links `.claude/agents`, `.claude/skills`, `.codex/agents`,
and `CLAUDE.md -> AGENTS.md` as part of the checkout.

## Daily Workflow

Most edits happen in the repo, then the owning app or shell is restarted.

| Change | Apply |
| --- | --- |
| Existing Fish config or function | Open a new shell, or run `exec fish` |
| Add/remove `fish/functions/*.fish` | Run `./scripts/link.sh` |
| Fish plugins | Edit `fish/fish_plugins`, then run `fish scripts/install-fish-plugins.fish` |
| Neovim config | Restart Neovim |
| Git, gh, bat, tealdeer config | Restart the app or open a new shell |
| Rex shortcuts | Run `rex config check` and `rex config reload` in Rex |
| Homebrew packages | Edit `Brewfile`, then run `brew bundle --file Brewfile` |
| Agent instructions and assets | Edit the source, run `rtk proxy ./scripts/audit-agent-config.sh`, then start a fresh client session. Run `scripts/link.sh` only when installation paths change. |

The `update_all` Fish function updates common tools sequentially by default and streams updater output so confirmation prompts are visible. Use `--parallel` or `--non-interactive` when prompts should be disabled. Mac App Store updates are skipped by default.

| What to update | Command |
| --- | --- |
| Current tools | `update_all` |
| Only Herdr's GitHub plugins | `herdr plugin update --yes` |
| Include plugins for an existing Herdr installation | `update_all --with-herdr-plugins` |

Homebrew updates the Herdr binary. Herdr updates plugins using the ref
recorded at installation. See the [Herdr guide](archive/herdr/README.md#herdr-plugins)
to move an older pinned install onto its repository's default branch.

`tbls` uses Homebrew core because its old `k1low/tap` formula is deprecated.

Homebrew installs the TypeScript Pi coding agent as `pi`. For the Rust port,
install the [official release](https://github.com/yannelli/pi-rust/releases)
with `PI_INSTALL_DIR="$HOME/.local/share/pi-rust"` using the upstream installer,
then symlink `~/.local/share/pi-rust/pi` to `~/.local/bin/pi-rust`.

If bundle checks report a `libtiff`/`webp` dependency cycle, compare the installed receipts with `brew info --json=v2 libtiff webp` and check `brew linkage webp`. The `webp` 1.6.0 macOS bottle still links to `libtiff`, while the [current formula](https://github.com/Homebrew/homebrew-core/blob/HEAD/Formula/w/webp.rb) disables TIFF input to avoid that cycle. In this case, rebuild just `webp` with `rtk proxy brew reinstall --build-from-source webp`, then verify with `rtk proxy brew bundle check --file Brewfile`.

```bash
update_all
update_all --parallel
update_all --non-interactive
update_all --no-brew
update_all --no-rust
update_all --no-nvim
update_all --with-mas
update_all --help
```

## Change Guide

| You want to change ... | Edit | Apply |
| --- | --- | --- |
| Shell environment, PATH, abbreviations | `fish/config.fish` and early PATH setup in `fish/conf.d/` | Open a new Fish shell or run `reload` in the affected pane |
| Television channels and appearance | `television/` | next picker invocation |
| Fish helper command | `fish/functions/*.fish` | `./scripts/link.sh` if adding/removing files |
| Fisher plugins | `fish/fish_plugins` | `fish scripts/install-fish-plugins.fish` |
| Neovim plugin or keymap | `nvim/lua/...` | restart Neovim |
| Git / gh | `git/config`, `gh/config.yml` | new shell or next command invocation |
| Homebrew package | `Brewfile` | `brew bundle --file Brewfile` |
| Project agent guidance | Root or nested `AGENTS.md` | agent audit, then a fresh client session |
| Reusable agent config | `.agents/` | agent audit; `./scripts/link.sh` only when installation paths change |

## Fish

`fish/config.fish` defines environment variables, abbreviations, and interactive tool integrations. Early PATH setup and mise/direnv hooks live in `fish/conf.d/`; custom commands autoload from `fish/functions/`.

Fisher manages four plugins: autopair for paired brackets and quotes, puffer-fish for input expansions, Sponge for failed-command cleanup in Fish history, and abbreviation-tips for shortcut reminders. All plugins, including Fisher, use reviewed tags or commits in `fish/fish_plugins`. Television owns interactive pickers, Fish records history, and zoxide ranks directories. Atuin is retired; retained history data is not removed by linking dotfiles.

Edit the desired plugin list, run `rtk proxy fish scripts/install-fish-plugins.fish`, then `reload` in existing terminals. The installer reconciles exact refs through Fisher and checks for incomplete installations; keep the live manifest and Fisher's internal variables outside Git. Routine `update_all` runs preserve the selected refs. The [Fish plugin guide](fish/README.md#plugin-policy-and-review-2026-10-10) records maintenance decisions and additional candidates.

Fish-specific editing and verification rules live in [`fish/AGENTS.md`](fish/AGENTS.md); `fish/CLAUDE.md` is a relative symlink to it.

Notable bindings:

| Key      | Action                                        |
| -------- | --------------------------------------------- |
| `Ctrl+G` | Select a ghq repository                       |
| `Alt+J`  | Select a Git/ghq repository                   |
| `Ctrl+B` | Select a Git branch                           |
| `Ctrl+F` | Television file and directory search          |
| `Ctrl+T` | Television completion for the current command |
| `Ctrl+R` | Search Fish command history with Television |
| `Ctrl+L` | Move the prompt to the top. Ghostty and Herdr retain earlier output in scrollback. |
| `Tab`    | Search history on an empty line. Complete the current command otherwise. |

Common abbreviations:

```bash
g=git        gst='git status'        gaa='git add --all'
gc='git commit -v'
gp='git push'                        gpl='git pull'
d=docker     dc='docker compose'     k=kubectl
cat=bat      grep=rg                 ls='eza --icons --group-directories-first'
find=fd      du=dust
sed=sd       ps=procs                top=btm       ping=gping
http=xh      hex=hexyl               bench=hyperfine
c='claude --dangerously-skip-permissions'  cl=claude
co='copilot --yolo'
cbare='claude --bare'                csafe='claude --safe-mode'
cdoc='claude doctor'                 cagents='claude agents'
cx='codex --dangerously-bypass-approvals-and-sandbox'
cxs='codex --sandbox workspace-write --ask-for-approval on-request'
cxro='codex --sandbox read-only'     cxe='codex exec'
cxr='codex resume'                   cxrev='codex review --uncommitted'
v=nvim       lg=lazygit              repo=git_tv_ghq
gwl='git worktree list'              gwa='git worktree add'
actx=ai_context                      actxc='ai_context | pbcopy'
```

`gcm` followed by Space expands to `git commit -m ''` with the cursor between the quotes.
`c`, `cx`, and `co` intentionally start unrestricted sessions. Use `cl` for normal Claude Code permissions, or `cxs` / `cxro` for constrained Codex sessions.

Use `wt switch <branch>` to enter a worktree in the current Fish shell. Inside
a Herdr pane, `hwt <branch>` focuses the workspace for an existing checkout,
opening the workspace if needed. See [Fish's workflow guide](fish/README.md#agent-assisted-workflow).

## Neovim

`nvim/` is a LazyVim configuration for understanding, reviewing, and correcting
agent-produced code. The agent implements; Neovim brings source navigation,
diffs, local edits, and verification output together.

Configuration layout:

- `nvim/lua/config/`: LazyVim bootstrap, options, keymaps, autocmds
- `nvim/lua/plugins/`: feature-grouped plugin specs
- UI: catppuccin mocha, file status in Incline, shortcut hints at the bottom of CodeDiff tabs, Noice, Snacks, Oil, Overlook
- Completion: `blink.cmp`
- AI: CopilotChat, herdr.nvim, Codex, Claude Code
- Search: Telescope for files/text, Snacks for editor-specific lists, Television for quickfix filtering, fff for typo-tolerant search
- Git: gitsigns, CodeDiff, Diffview, LazyGit, Snacks gitbrowse
- Rust: rustaceanvim, crates.nvim, neotest, DAP

Start with the [daily review workflow and architecture](nvim/README.md).
Open a file in the agent's worktree and press `Space g R` to review its changes.
From the diff, `Space g w` selects another worktree and `Space g W` selects another repository.
The Codex action menu (`<leader>om`) connects project diffs, unsaved files,
verification commands, and follow-up requests. Commands run against saved files
in the agent's working directory; success describes that run, not later edits.
Use separate Git worktrees for concurrent tasks.

See [keymaps](nvim/keymaps.md) for operations and [maintenance](nvim/maintenance.md)
for dependency updates, native builds, and isolated tests. Restart Neovim after
configuration changes.

## Terminals

[Rex](rex/README.md) is the active terminal. Previous settings are in [archive/ghostty](archive/ghostty/README.md), [archive/herdr](archive/herdr/README.md), and [archive/warp](archive/warp/README.md).

## Validation

Run the checks that match the files you changed.

```bash
rtk proxy brew bundle check --file Brewfile
rtk proxy ./scripts/audit-agent-config.sh
```

The agent audit checks file layout and metadata. To verify which instructions
the clients load, follow the [client checks](.agents/README.md#validation).
Installation and plugin application commands are listed under [Setup](#setup).

For Rex, run `rex config check`, reload with `rex config reload`, then check `rex keymap --json` for diagnostics.

For AI-history-derived changes, start with a bounded local aggregate from the installed Rust `nippo` CLI. Follow [`home-history-distill`](.agents/skills/home-history-distill/SKILL.md) for redaction and evidence review; do not commit raw logs.

```bash
rtk proxy nippo collect --days 7 --stats-only
```

For Fish, syntax-check each edited `.fish` file with `rtk proxy fish -n`.
The [Fish validation table](fish/AGENTS.md#verify) lists the matching startup,
prompt, completion and plugin tests.

For Neovim, follow [the required checks and isolated integration tests](nvim/maintenance.md#検証).
AI integration tests use a separate HOME and XDG directories, with installed
plugins referenced from the test environment. Loading plugins alone does not
verify their operations, provider authentication, or live AI requests.

## Local State

These files are intentionally not tracked:

- `~/.config/fish/fish_variables`
- `~/.config/fish/local.fish`
- shell history and Atuin databases
- Warp `settings.toml`
- Herdr sessions, logs, saved SSH machines, plugin checkouts, and generated hooks
- Herdr plugin state and local settings, including machine-local reviewr settings
- tool caches, runtime state, and secrets

## Troubleshooting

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
