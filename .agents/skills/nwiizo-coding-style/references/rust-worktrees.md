# Cargo builds across worktrees

Enable kache before the first Cargo check, build or test, including in the
original checkout. If missing, install it once with
`rtk proxy cargo binstall --locked kache`.

If Cargo already uses kache, run the project's usual commands. Otherwise use
a command-local wrapper for this work, for example
`rtk proxy env RUSTC_WRAPPER=kache cargo test --workspace`. Preserve any compiler
wrapper required by the project.

For requested user-wide setup, preview `rtk proxy kache init --check` before
applying `rtk proxy kache init`. The Unix setup also configures shell integrations
and a background service. After setup, run `rtk proxy kache doctor --probe`
with the build's wrapper environment to verify local compilation, storage and
restoration.

Keep Cargo's default `target/` per worktree or a distinct target directory for
each concurrent build. Kache shares eligible outputs when inputs, toolchain and
build settings match. See the [upstream worktree guide](https://ninja.kunobi.com/docs/kache/getting-started/worktrees).
