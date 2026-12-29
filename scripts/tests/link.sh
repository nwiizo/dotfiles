#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-link-test.XXXXXX")"
trap 'rm -rf -- "$fixture"' EXIT
export HOME="$fixture/test home"
export XDG_CONFIG_HOME="$HOME/.config"
config="$HOME/.config"
functions="$config/fish/functions"
backups="$HOME/.dotfiles-link-backups"
mkdir -p "$functions" "$config/herdr" "$config/rex"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

echo original >"$config/rex/init.lua"
ln -s "$repo/rex/prefix.lua" "$config/rex/prefix.lua"
ln -s "$repo/nvim" "$config/nvim"
ln -s "$repo/fish/functions/update_all.fish" "$functions/update_all.fish"
ln -s "$repo/herdr/config.toml" "$config/herdr/config.toml"
ln -s "$repo/fish/functions/retired.fish" "$functions/retired.fish"
ln -s "$repo/config/fish/functions/removed.fish" "$functions/removed.fish"
ln -s "$repo/config/fish/functions/removed.fish" "$functions/local-alias.fish"
ln -s "$fixture/missing" "$functions/external.fish"
echo local >"$functions/local.fish"

"$repo/scripts/link.sh" --rex-only
[[ -L "$config/herdr/config.toml" && -L "$functions/retired.fish" ]] || fail "Rex-only touched another tool"
[[ "$(readlink "$config/rex/init.lua")" == "$repo/config/rex/init.lua" ]] || fail "Rex entrypoint"
[[ "$(readlink "$config/rex/prefix.lua")" == "$repo/config/rex/prefix.lua" ]] || fail "Rex migration"
[[ "$(readlink "$config/nvim")" == "$repo/nvim" ]] || fail "Rex-only migrated Neovim"
grep -qx original "$backups"/*"$config/rex/init.lua" || fail "original settings missing from backup"

"$repo/scripts/link.sh"
[[ ! -L "$config/herdr/config.toml" ]] || fail "old managed link still installed"
cmp "$repo/archive/herdr/config.toml" "$config/herdr/config.toml"
[[ -d "$config/nvim" && "$(readlink "$config/nvim")" == "$repo/config/nvim" ]] || fail "Neovim migration"
[[ "$(readlink "$functions/update_all.fish")" == "$repo/config/fish/functions/update_all.fish" ]] || fail "Fish migration"
[[ ! -L "$functions/retired.fish" && ! -L "$functions/removed.fish" ]] || fail "retired managed link still installed"
[[ -L "$functions/local-alias.fish" && -L "$functions/external.fish" ]] || fail "unrelated link removed"
[[ -x "$HOME/.local/bin/power_pull" ]] || fail "pull helper is not executable"
grep -qx local "$functions/local.fish" || fail "local function lost"

echo customized >"$config/herdr/config.toml"
"$repo/scripts/link.sh"
grep -qx customized "$config/herdr/config.toml" || fail "local changes overwritten"
copies=("$backups"/*)
[[ ${#copies[@]} -eq 1 ]] || fail "relinking created unnecessary backups"
[[ ! -L "${copies[0]}$config/rex/prefix.lua" ]] || fail "old managed link backed up as local settings"
echo "PASS: scoped linking, backups, archived settings and independent links"
