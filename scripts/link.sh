#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
backup_suffix="pre-dotfiles-link-$(date +%Y%m%d%H%M%S)"
backup_root="$HOME/.dotfiles-link-backups/$backup_suffix"
backup_created=false

report_link_error() {
  local status="$?"
  if [[ "$backup_created" == true ]]; then
    echo "Linking failed; conflicting paths were moved to $backup_root" >&2
  fi
  exit "$status"
}
trap report_link_error ERR

backup_if_needed() {
  local target="$1"

  [[ -e "$target" || -L "$target" ]] || return 0

  local backup="$backup_root$target"
  mkdir -p "$(dirname "$backup")"
  mv "$target" "$backup"
  backup_created=true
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

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return 0
  fi

  mkdir -p "$(dirname "$target")"
  backup_if_needed "$target"
  ln -s "$source" "$target"
}

link_dir_children() {
  local source_dir="$1"
  local target_dir="$2"

  ensure_dir "$target_dir"
  for target in "$target_dir"/*; do
    [[ -L "$target" ]] || continue
    local dest
    dest="$(readlink "$target" || true)"
    if [[ "$dest" == "$source_dir"/* && ! -e "$dest" ]]; then
      rm -f "$target"
    fi
  done

  for source in "$source_dir"/*; do
    [[ -e "$source" ]] || continue
    link_path "$source" "$target_dir/$(basename "$source")"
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
  link_path "$repo/rex/prefix.lua" "$HOME/.config/rex/prefix.lua"
  link_path "$repo/rex/init.lua" "$HOME/.config/rex/init.lua"
  link_path "$repo/rex/navigation.lua" "$HOME/.config/rex/navigation.lua"
  link_path "$repo/rex/rexdiff.lua" "$HOME/.config/rex/rexdiff.lua"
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
    echo "Linked Rex settings from $repo/rex"
    if [[ "$backup_created" == true ]]; then
      echo "Backed up conflicting paths under $backup_root"
    fi
    exit 0
  fi
  echo "Usage: $0 [--rex-only]" >&2
  exit 2
fi

link_path "$repo/fish/config.fish" "$HOME/.config/fish/config.fish"
link_dir_children "$repo/fish/conf.d" "$HOME/.config/fish/conf.d"
link_dir_children "$repo/fish/functions" "$HOME/.config/fish/functions"

link_path "$repo/nvim" "$HOME/.config/nvim"
detach_archived_link ghostty/config "$HOME/.config/ghostty/config"
link_rex
detach_archived_link herdr/config.toml "$HOME/.config/herdr/config.toml"
detach_archived_link herdr/app-keys.json "$HOME/.config/herdr-app/keys.json"
detach_archived_link herdr/plugins/reviewr.toml "$HOME/.config/herdr/plugins/config/persiyanov.reviewr/config.toml"
link_path "$repo/gpane/config.yaml" "$HOME/.config/gpane/config.yaml"
link_path "$repo/bat/config" "$HOME/.config/bat/config"
link_path "$repo/uv/.python-version" "$HOME/.config/uv/.python-version"
# Atuin is retired. Leave any local configuration and history data alone.
remove_managed_link "$HOME/.config/atuin/config.toml" "$repo/atuin/config.toml"
link_path "$repo/television/config.toml" "$HOME/.config/television/config.toml"
link_dir_children "$repo/television/cable" "$HOME/.config/television/cable"
link_path "$repo/tealdeer/config.toml" "$HOME/.config/tealdeer/config.toml"
link_path "$repo/git/config" "$HOME/.config/git/config"
link_path "$repo/gh/config.yml" "$HOME/.config/gh/config.yml"
link_path "$repo/git/power_pull.sh" "$HOME/.local/bin/power_pull"
chmod +x "$HOME/.local/bin/power_pull"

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
if [[ "$backup_created" == true ]]; then
  echo "Backed up conflicting paths under $backup_root"
fi
