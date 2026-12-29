---
name: add-config
description: Change shell, app, or agent configuration managed by these dotfiles and verify the effective settings at the installed location.
---

# Trace a setting from source to use

Use the [directory index](../../../README.md#documentation-map) and the tool's
README to find the source, installed link, and process that reads the setting.
Check where the link resolves. Edit the repository source and keep personal
overrides and runtime state outside Git.

- For Fish or Neovim, follow the [Fish](../../../config/fish/AGENTS.md) or
  [Neovim](../../../config/nvim/AGENTS.md) instructions.
- For [agents and skills](../../README.md), verify both clients. Read the
  [cctx notes](references/claude-accounts.md) for Claude account switching.
- For a missing binary, follow [package installation](../add-package/SKILL.md).

## Apply and verify

For an existing link, reload the app or start a fresh session. When adding,
removing, or changing an installed path, adjust the script only if its rules
do not cover the change. Run `rtk proxy ./scripts/link.sh` and inspect the links.

Run the [required checks](../../../AGENTS.md#verify-the-result). Exercise the
user operation, including any lazy-loaded feature. Report what took effect,
what remains unobserved, and which changes require a restart, new tab, or session.
