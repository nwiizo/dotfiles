# Neovim Configuration

This directory configures LazyVim on Neovim 0.12+. Check the
[architecture and local dependencies](README.md) before changing plugin
boundaries. Document user workflows there and operations in [keymaps.md](keymaps.md).

## Change a plugin or option

- Put options, keymaps and autocmds in `lua/config/`. Choose the feature file
  under `lua/plugins/` for a spec, such as `coding.lua` for editing, `ui.lua`
  for display, `navigation.lua` for search or `ai.lua` for AI clients.
- Keep a single `lazy.setup()` in `lua/config/lazy.lua`. Import LazyVim,
  verified Extras, then `plugins`. Avoid top-level `require()` calls that
  load plugins during spec collection.
- Inspect installed defaults and [LazyVim's override rules](https://www.lazyvim.org/configuration/plugins).
  Prefer [`opts`](https://lazy.folke.io/spec) for setup values. Reserve `config`
  for additional initialization. Preserve nested defaults and chain existing
  `on_attach` callbacks. Append list entries explicitly unless `opts_extend`
  already covers the list.
- Before upgrading, compare the lockfile and installed revision with the
  stable tag, changelog and release notes. Check Neovim requirements and
  plugin APIs. Avoid extra version pins and upgrades for documentation alone.
  Track `lazy-lock.json` and limit `:Lazy update` to the requested plugins.
  `:Lazy restore` reproduces locked revisions. Check each local `dir` plugin
  in its own repository because the lockfile cannot restore it.

## Preserve the affected workflow

| Area | Expected behavior |
|---|---|
| Startup | Oil opens directories immediately. Load better-escape after `User LazyVimKeymaps` so `jk` works on the first Visual selection. |
| Display | Incline, modes and Noice provide file, mode and command information. Keep lualine and bufferline disabled. |
| Search | Telescope handles file and text search and `<leader>sR` resume. Keep targeted mappings. The Telescope Extra also remaps structured pickers and LSP keys. |
| Pickers | Snacks handles structured lists, agent actions and unsaved files. Use fff for typo tolerance and Television for quickfix filtering and `<leader>gT`. |
| Language tools | Blink provides completion and snippets. CopilotChat loads on demand. `:LspHour` enables language servers for one hour. |
| Writing and saving | Keep automatic spelling checks and markdownlint off for Japanese prose. LazyVim owns format-on-save so `<leader>uf` works. Leave Conform's `format_on_save` unset and Quicker's `edit.autosave = false`. |
| External edits | Preserve unsaved edits, both sides of conflicts, final-newline state and Undo. |

Use Neovim 0.12 APIs such as `vim.uv` and `buf` in keymap options. Keep the
refactoring v2 operations, `refactoring.debug`, `lewis6991/async.nvim` and
operator motions. Cleanup uses mini.ai's `ag` text object, so its expression
mapping needs `remap = true`.

## Change a keymap

Check the sequence, mode and buffer scope in [keymaps.md](keymaps.md) and
the effective mappings. Keep custom leader sequences to two keys after
`<leader>` and preserve existing LazyVim sequences.

- Reserve `<leader>a*` for shared AI actions, `<leader>o*` for Codex,
  `<leader>R*` for refactoring and `<leader>h*` for hunks. Rust and Cargo.toml
  can share `<leader>r*` through buffer-local mappings.
- Declare shared AI mappings in lazy.nvim's `keys` spec and match selection
  hints to the keys. `<leader>an` rejects a Claude diff.
- Disable an inherited mapping in every original mode. Yanky's old `<leader>p`
  needs both `n` and `x`. Use `x` for Visual-only mappings.

## Verification

Run the root StyLua, lockfile JSON and headless startup checks. Run StyLua
on changed tests too. Follow the [isolated test setup and test list](maintenance.md#検証)
before loading AI integrations. Use a temporary HOME and XDG directories,
copy the configuration and reference installed plugins, parsers, Mason and
local repositories. Keep authenticated AI calls out of regression tests.

Exercise the changed command, module or mapping after its lazy load. For
shared keys, vary plugin load order when it can affect the binding.

| Change | Regression check in `tests/` |
|---|---|
| Search roots, hidden and ignored files, selection or resume | `search_workflow.lua` |
| Shared AI or Yanky keys | `keymap_conflicts.lua` dispatches real keys with the external AI action replaced |
| Debug operators or whole-buffer cleanup | `refactoring.lua` |
| External edits and Undo | `external_changes.lua` |

After API changes, run `:checkhealth vim.deprecated`. For Treesitter updates,
run `:checkhealth nvim-treesitter`. Report which operations ran and what
still needs an interactive UI or live service.
