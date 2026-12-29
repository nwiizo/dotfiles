# Fish Configuration

Keep Fish usable in scripts and interactive shells. Check
[ownership and loading](README.md#ownership-and-loading) before changing a
hook, completion or shortcut. Each integration should have one owner.

## Choose the edit location

| File | Responsibility |
|---|---|
| `conf.d/00-paths.fish` | Paths required by later startup snippets |
| `conf.d/` | Early setup and vendor overrides. Keep the upstream basename and explain why the mise and direnv overrides replace vendor snippets. |
| `config.fish` | Environment, abbreviations and interactive integrations |
| `functions/<name>.fish` | Autoloaded commands |
| `functions/fish_user_key_bindings.fish` | User bindings. Prefer [named keys and input functions](https://fishshell.com/docs/current/cmds/bind.html). |
| Active Fish config directory's `local.fish` | Machine settings and credentials. Keep this file outside Git. |

`conf.d` runs before `config.fish`. Both snippets and `local.fish` run in
non-interactive shells. Guard UI, bindings, prompts and interactive hooks
with `status is-interactive`. Use full version manager activation interactively
and shims for non-interactive commands where supported.

Use `fish_add_path --path` for managed paths. Keep repository policy out of
universal `fish_user_paths` and never edit `fish_variables` by hand.
Cache static integration code by executable path, modification time and init
arguments. Update the cache key when exclusions change. Cache the hook that
runs `direnv export` or `mise hook-env` and compute its output per directory.

## Apply a change

- Link individual snippets and functions so Fisher can manage neighboring
  files. Run `rtk proxy ./scripts/link.sh` from the repository root when
  installed paths change. Tests and instructions stay in the repository.
- After editing a linked file, start a new shell or use `reload`. The startup
  guard skips a second `source config.fish` in the same shell.
- Preserve standard command behavior and the approved `c`, `cx` and `co`
  expansions. Document visible abbreviations for incompatible replacements
  in the README. For new binaries, follow the [Rust-first CLI policy](README.md#rust-first-cli-policy)
  and update `Brewfile`.
- Before adding a plugin, identify the gap in Fish or current integrations
  and check maintenance and compatibility issues. Pin reviewed tags or
  commits in `fish_plugins`. Follow [the installer procedure](README.md#applying-and-checking-plugins)
  in a separate process. An in-process update can replace the Sponge
  compatibility functions until the next shell. Let Fisher reconcile refs
  and file inventories. Keep the generated live manifest a regular file.

## Verify

Run the applicable checks from the repository root.

| Change | Check |
|---|---|
| Fish source | `rtk proxy fish -n` on each changed `.fish` file |
| Startup, XDG paths, mise shims or Worktrunk | `rtk proxy fish --no-config fish/tests/startup.fish` |
| Herdr command completion or Carapace exclusions | `rtk proxy fish --no-config fish/tests/herdr_completion.fish` |
| Plugin installer | `rtk proxy fish --no-config fish/tests/install_plugins.fish` |
| Prompt | `rtk proxy fish --no-config fish/tests/prompt.fish` |
| Television helpers | `rtk proxy fish --no-config fish/tests/television.fish` |
| Repository ranking | Also run `rtk proxy fish --no-config fish/tests/repo_picker.fish` |
| Tool updater | `rtk proxy fish --no-config fish/tests/update_all.fish` |

For startup changes, check both interactive and non-interactive shells.
For PATH or hook dependencies, also try a minimal inherited PATH. When
investigating performance, warm the caches, run the startup profiler or
benchmark sequentially and check variance before attributing a difference.

The installer test uses local fixtures in an isolated home. For plugin
changes, also apply the installer, compare `fisher list` with `fish_plugins`
and exercise the affected event or shortcut. Inspect bindings after the
first prompt, when the keymap is initialized.
