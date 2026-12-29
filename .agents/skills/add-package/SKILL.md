---
name: add-package
description: Install a macOS CLI or app and track it in the Brewfile. Distinguish a single package request from full environment setup.
---

# Make the requested package usable

Use `rtk proxy brew search` and `rtk proxy brew info` to identify the source,
formula or cask, and executables. Compare the Brewfile with the installation.
List each directly required tool once in the appropriate group, even if another
package already installs it as a dependency.

| Request or state | Action |
|---|---|
| Already installed but missing from the Brewfile | Record the package and check which installation is in use |
| Single package | Install only the requested formula or cask and its dependencies |
| Full environment setup | Follow the [setup procedure](../../../README.md#setup) |
| Unavailable through Homebrew | Use a supported installation method within scope and explain how the package is tracked |

For shell integration follow [configuration changes](../add-config/SKILL.md).
Leave unrelated packages and cleanup alone.

Check the executable resolved on PATH and its version, or the installed cask.
Run `rtk proxy brew bundle check --file Brewfile` and distinguish any unrelated
missing packages from failure of the requested install. Reuse a passing check
while its inputs are unchanged.
