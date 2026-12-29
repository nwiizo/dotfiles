#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config="$repo/config"
backup_root=

report_backups() {
  if [[ -n "$backup_root" ]]; then
    echo "Backed up conflicting paths under $backup_root" >&2
  fi
}
trap report_backups EXIT

backup_if_needed() {
  local target="$1"

  [[ -e "$target" || -L "$target" ]] || return 0

  if [[ -z "$backup_root" ]]; then
    mkdir -p "$HOME/.dotfiles-link-backups"
    backup_root="$(mktemp -d "$HOME/.dotfiles-link-backups/pre-dotfiles-link-$(date +%Y%m%d%H%M%S).XXXXXX")"
  fi
  local backup="$backup_root$target"
  mkdir -p "$(dirname "$backup")"
  mv "$target" "$backup"
}

ensure_dir() {
  local target="$1"

  if [[ -d "$target" && ! -L "$target" ]]; then
    return 0
  fi

  backup_if_needed "$target"
  mkdir -p "$target"
}

link_path() {
  local source="$1"
  local target="$2"

  if [[ ! -e "$source" ]]; then
    echo "Missing link source: $source" >&2
    return 1
  fi
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return 0
  fi

  mkdir -p "$(dirname "$target")"
  # A link to the former top-level source belongs to this installation.
  if [[ "$source" == "$config/"* ]]; then
    remove_managed_link "$target" "$repo/${source#"$config/"}"
  fi
  backup_if_needed "$target"
  ln -s "$source" "$target"
}

link_dir_children() {
  local source_dir="$1" target_dir="$2" source target

  if [[ ! -d "$source_dir" ]]; then
    echo "Missing link source: $source_dir" >&2
    return 1
  fi
  ensure_dir "$target_dir"
  for target in "$target_dir"/*; do
    [[ -L "$target" && ! -e "$target" ]] || continue
    # Only the matching basename could have been installed by the loop below.
    remove_managed_link "$target" "$source_dir/${target##*/}"
    if [[ "$source_dir" == "$config/"* ]]; then
      remove_managed_link "$target" "$repo/${source_dir#"$config/"}/${target##*/}"
    fi
  done

  for source in "$source_dir"/*; do
    [[ -e "$source" ]] || continue
    link_path "$source" "$target_dir/${source##*/}"
  done
}

remove_managed_link() {
  local target="$1"
  local expected="$2"

  if [[ -L "$target" && "$(readlink "$target")" == "$expected" ]]; then
    rm -f "$target"
  fi
}

link_rex() {
  local file
  for file in prefix.lua init.lua navigation.lua rexdiff.lua; do
    link_path "$config/rex/$file" "$HOME/.config/rex/$file"
  done
}

# Existing installations keep their last settings after the source moves to archive/.
detach_archived_link() {
  local source="$1" target="$2" copy
  [[ -L "$target" && "$(readlink "$target")" == "$repo/$source" ]] || return 0
  copy="$(mktemp "${target}.XXXXXX")"
  if ! cp -p "$repo/archive/$source" "$copy" || ! mv -f "$copy" "$target"; then
    rm -f "$copy"
    return 1
  fi
}

if [[ $# -gt 0 ]]; then
  if [[ $# -eq 1 && "$1" == --rex-only ]]; then
    link_rex
    echo "Linked Rex settings from $config/rex"
    exit 0
  fi
  echo "Usage: $0 [--rex-only]" >&2
  exit 2
fi

link_path "$config/fish/config.fish" "$HOME/.config/fish/config.fish"
link_dir_children "$config/fish/conf.d" "$HOME/.config/fish/conf.d"
link_dir_children "$config/fish/functions" "$HOME/.config/fish/functions"

link_path "$config/nvim" "$HOME/.config/nvim"
detach_archived_link ghostty/config "$HOME/.config/ghostty/config"
link_rex
detach_archived_link herdr/config.toml "$HOME/.config/herdr/config.toml"
detach_archived_link herdr/app-keys.json "$HOME/.config/herdr-app/keys.json"
detach_archived_link herdr/plugins/reviewr.toml "$HOME/.config/herdr/plugins/config/persiyanov.reviewr/config.toml"
link_path "$config/gpane/config.yaml" "$HOME/.config/gpane/config.yaml"
link_path "$config/bat/config" "$HOME/.config/bat/config"
link_path "$config/uv/.python-version" "$HOME/.config/uv/.python-version"
# Atuin is retired. Leave any local configuration and history data alone.
remove_managed_link "$HOME/.config/atuin/config.toml" "$repo/atuin/config.toml"
link_path "$config/television/config.toml" "$HOME/.config/television/config.toml"
link_dir_children "$config/television/cable" "$HOME/.config/television/cable"
link_path "$config/tealdeer/config.toml" "$HOME/.config/tealdeer/config.toml"
link_path "$config/git/config" "$HOME/.config/git/config"
link_path "$config/gh/config.yml" "$HOME/.config/gh/config.yml"
link_path "$config/git/power_pull.sh" "$HOME/.local/bin/power_pull"

if command -v brew >/dev/null 2>&1; then
  brew_prefix="$(brew --prefix)"
  docker_compose_plugin="$brew_prefix/lib/docker/cli-plugins/docker-compose"
  docker_compose_target="$HOME/.docker/cli-plugins/docker-compose"
  if [[ -e "$docker_compose_plugin" ]]; then
    link_path "$docker_compose_plugin" "$docker_compose_target"
  else
    remove_managed_link "$docker_compose_target" "$docker_compose_plugin"
    echo "Docker Compose plugin not found at $docker_compose_plugin; run brew bundle --file $repo/Brewfile" >&2
  fi
fi

remove_managed_link "$HOME/.local/bin/ghostty-notification-bell" "$repo/ghostty/notification-bell.sh"
detach_archived_link ghostty/claude-notification.sh "$HOME/.local/bin/ghostty-claude-notification"

# Warp is archived. Remove only links installed by this repository.
remove_managed_link "$HOME/.warp/keybindings.yaml" "$repo/warp/keybindings.yaml"
for source in "$repo/archive/warp/themes/"*.yaml "$repo/archive/warp/workflows/"*.yaml; do
  relative="${source#"$repo/archive/warp/"}"
  remove_managed_link "$HOME/.warp/$relative" "$repo/warp/$relative"
done

nippo_claude_skill="$HOME/ghq/github.com/nwiizo/nippo/.claude/skills/nippo"
nippo_codex_skill="$HOME/ghq/github.com/nwiizo/nippo/.agents/skills/nippo"
suiko_skill="$HOME/ghq/github.com/nwiizo/suiko/skills/suiko"

link_path "$repo/.agents/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
link_path "$repo/.agents/RTK.md" "$HOME/.claude/RTK.md"
link_path "$repo/.agents/claudeignore" "$HOME/.claude/.claudeignore"
link_path "$repo/.agents/agents" "$HOME/.claude/agents"
remove_managed_link "$HOME/.claude/docs" "$repo/.agents/docs"
remove_managed_link "$HOME/.claude/rules" "$repo/.agents/rules"
link_dir_children "$repo/.agents/skills" "$HOME/.claude/skills"
[[ -d "$nippo_claude_skill" ]] && link_path "$nippo_claude_skill" "$HOME/.claude/skills/nippo"
# Codex keeps its own customized copy at ~/.codex/skills/home-suiko.
[[ -d "$suiko_skill" ]] && link_path "$suiko_skill" "$HOME/.claude/skills/suiko"

# ~/.agents is the cross-client Agent Skills location. Product-specific
# agents, rules, and docs stay under ~/.claude or ~/.codex.
remove_managed_link "$HOME/.agents/agents" "$repo/.agents/agents"
remove_managed_link "$HOME/.agents/docs" "$repo/.agents/docs"
remove_managed_link "$HOME/.agents/rules" "$repo/.agents/rules"
link_dir_children "$repo/.agents/skills" "$HOME/.agents/skills"
[[ -d "$nippo_codex_skill" ]] && link_path "$nippo_codex_skill" "$HOME/.agents/skills/nippo"

# Use the skill shipped with Poppo. Preserve independently installed skills.
poppo_skill=
for app in "$HOME/Applications/Poppo.app" /Applications/Poppo.app; do
  bundled="$app/Contents/Resources/skills/poppo"
  if [[ -f "$bundled/SKILL.md" ]]; then
    [[ -n "$poppo_skill" ]] || poppo_skill="$bundled"
  else
    remove_managed_link "$HOME/.claude/skills/poppo" "$bundled"
    remove_managed_link "$HOME/.codex/skills/poppo" "$bundled"
  fi
done
if [[ -n "$poppo_skill" ]]; then
  for target in "$HOME/.claude/skills/poppo" "$HOME/.codex/skills/poppo"; do
    [[ ! -e "$target" && ! -L "$target" ]] || continue
    link_path "$poppo_skill" "$target"
  done
fi

link_path "$repo/.agents/RTK.md" "$HOME/.codex/RTK.md"
link_path "$repo/.agents/codex/AGENTS.md" "$HOME/.codex/AGENTS.md"
link_dir_children "$repo/.agents/codex/agents" "$HOME/.codex/agents"

echo "Linked dotfiles from $repo"
