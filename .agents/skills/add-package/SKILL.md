---
name: add-package
description: macOS に CLI やアプリを導入し、この dotfiles の Brewfile に記録する。単体の導入と環境全体のセットアップを区別する。
---

# Install and Track a Package

Check the requested formula or cask with `rtk proxy brew search` and
`rtk proxy brew info`; inspect the existing Brewfile for duplicates.
Keep its grouping and record directly required binaries explicitly, even when
currently installed as a transitive dependency.

Use `rtk proxy brew bundle check --file Brewfile` to identify missing packages.
For a single request, install only the requested formula or cask and its
dependencies. Reserve applying the full bundle for requested environment setup.
Separate unrelated missing packages from a failed installation.

Verify the binary resolved on PATH and its version, or the installed cask,
then confirm the bundle check. Reuse that result if nothing changed.
For shell integration use [add-config](../add-config/SKILL.md).

If Homebrew cannot supply the requested package, use its supported installation
method within the request and state how it is tracked.
Uninstalling unrelated packages or running cleanup is outside an installation request.
