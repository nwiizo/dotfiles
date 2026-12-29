---
name: add-config
description: この dotfiles で管理するシェル、アプリ、エージェントの設定を変更し、インストール先で反映を確認する。
---

# Apply Managed Configuration

Find the maintained source and installation path in the
[directory index](../../../README.md#documentation-map). Edit the source.

Read the affected area's README. For [Fish](../../../fish/AGENTS.md) or
[Neovim](../../../nvim/AGENTS.md), follow its editing and verification rules.
For [agents and skills](../../README.md), check both clients. Read
[Claude account switching](references/claude-accounts.md) only for that feature.

Keep application settings, installation, and runtime state distinct.
Run `rtk proxy ./scripts/link.sh` when an installed path changes. Edit the
script only for paths it does not already manage. For a required binary use
[add-package](../add-package/SKILL.md).

Run the [required checks](../../../AGENTS.md#verify-the-result) and exercise the changed behavior.
Report reload requirements and behavior that was saved but not observed.
