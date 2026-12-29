# Rex

| File | What to edit |
| --- | --- |
| [prefix.lua](prefix.lua) | The shared prefix key, currently `ctrl+q`. Press it twice to send the literal key. |
| [init.lua](init.lua) | Actions, shortcuts, Zellij modes, and optional plugins. |
| [navigation.lua](navigation.lua) | Repeated pane movements and the idle timeout. |
| [rexdiff.lua](rexdiff.lua) | Diff review settings and the second key of its shortcut. |
| [macos-defaults.sh](macos-defaults.sh) | Rex.app preferences for the sidebar, Dock badge, and terminal font. |

## Setup on macOS

Install [Rex](https://www.superlogical.com/rex), then run these commands from the dotfiles checkout. The regular bootstrap links the Lua files into `~/.config/rex/` and installs the pinned plugins. To link just the Rex settings, use the first command below.

```sh
./scripts/link.sh --rex-only
bash scripts/install-rex-plugins.sh
rex config check
rex config reload
rex keymap --json | jq '.diagnostics'
```

Run the Rex commands in a Rex terminal connected to the server you want to update. A successful check has no warnings, and the diagnostics list after reload is empty.

The [plugin installer](../../scripts/install-rex-plugins.sh) restores [rexdiff v0.5.3](https://github.com/rednafi/rexdiff/releases/tag/v0.5.3) and [rex-fingers v0.7.0](https://github.com/xeind/rex-fingers/releases/tag/v0.7.0) from checksum-verified macOS releases. It installs the executables under `~/.config/rex/plugins/`. The rexdiff installer generates `~/.config/rex/rexdiff_toggle.lua` with the local executable path. Update the versions and both architectures’ release checksums together. The base keymap can load before installing the plugins.

## Terminal font and session sidebar

Run `rtk proxy bash scripts/macos-defaults.sh --apply` from the dotfiles checkout to apply the [macOS preference profile](../../docs/macos.md). It places the sidebar on the left and keeps all sessions visible. Tabs show the activity reported by their programs.

The profile sets the terminal to **Hack Nerd Font Mono, 24 pt**, matching Ghostty. The Brewfile installs the font with its bold and italic faces. Ligatures and synthetic styles are disabled.

Press `Cmd+.` or click **Activity** in the sidebar to filter by activity, including idle agents. Press `Cmd+.` again to return to all sessions.

## Shortcuts

Keep the standalone `rex-lazygit` checkout at `~/ghq/github.com/nwiizo/rex-lazygit`.
Rex passes the shared prefix to its `lazygit.lua` on reload. Edit the
shortcut's second key and split placement in that checkout.

With the local `workspace_2026/tools/rex-nvim` checkout, run `rex do nvim` in a Rex terminal to open Neovim in the same directory. It opens on the right when the terminal is at least 160 columns wide and below it otherwise.

Press and release the first key before the second. The `Ctrl+Q` right and down splits use the working directory of the source pane’s foreground process when available. From the CLI, use `rex split -c "$PWD"` to pass the shell’s current directory.

| Keys | Action |
| --- | --- |
| `Ctrl+Q` → `c` | Open a shell in a new tab at the current terminal's working directory. |
| `Ctrl+Q` → `g` | Open LazyGit in a pane to the right, at the worktree root or the current directory outside Git. Press `q` to return. |
| `Ctrl+Q` → `n` / `p` | Next / previous tab in this session. |
| `Ctrl+Q` → `1`–`9` | Go directly to the numbered tab. |
| `Ctrl+Q` → `,` | Rename the current tab. |
| `Ctrl+Q` → `t` | Enter tab mode. In normal mode, plain `Ctrl+T` goes to Fish or the foreground program. |
| `Ctrl+Q` → `/` | Search the current terminal's scrollback, including build and test output. |
| `Ctrl+Q` → `Shift+C` | Enter copy mode. Use `/` to search, `v` or `Shift+V` to select text or lines, and `y` to copy. |
| `Ctrl+Q` → `\|` | Split right. Use Shift with the JIS yen key or the US backslash key. |
| `Ctrl+Q` → `¥` | Split right using the JIS yen key without Shift. |
| `Ctrl+Q` → `v` / `-` | Split right / down. |
| `Ctrl+Q` → `←` / `→` / `↑` / `↓` | Keep pressing the arrows to move between panes. Movement stops at the layout edge. |
| `Ctrl+Q` → `h` / `j` / `k` / `l` | Focus the pane to the left, below, above, or right. Hold Shift with the letter to resize in that direction. |
| `Ctrl+Q` → `z` | Zoom the focused pane to fill the tab. Press the sequence again to restore the split layout. |
| `Ctrl+Q` → `Ctrl+V` | Open Neovim in a split (`rex do nvim`). |
| `Ctrl+Q` → `[` / `]` | Previous / next session. |
| `Ctrl+Q` → `Ctrl+Q` | Send a literal Ctrl+Q to the terminal program. |
| `Ctrl+Q` → `Ctrl+R` | Open or close rexdiff beside the focused agent. |
| `Ctrl+Q` → `y` | Show rex-fingers hints for the focused pane. Type a hint to copy its path or URL. |
| `Cmd+K` | Open the Rex session picker. |

After `Ctrl+Q` and the first movement, you can mix arrows and `h`, `j`, `k`, `l`. Pause for about 0.8 seconds to resume typing, or press `Esc` to finish immediately. The macOS preference profile enables **Settings → General → Remote Control** so the idle timer can ask the originating Rex client to leave navigation mode.

## Japanese input

Follow the [macOS input guide](../../docs/macos.md#japanese-input-on-the-local-mac)
to select **ひらがな（Mozkey）** and check conversion. Rex-fingers reads hint
keys in its floating window. Keep `overlay = "float"` and `window_key = false`
together in [init.lua](init.lua) so letters, Space and Return reach the input
method during ordinary typing.
