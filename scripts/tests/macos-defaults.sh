#!/bin/bash
set -euo pipefail

fixture="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-defaults-test.XXXXXX")"
trap 'rm -rf -- "$fixture"' EXIT
# Only use an absolute plist path. A temporary HOME alone does not isolate defaults.
domain="$(cd "$fixture" && pwd -P)/test preferences"
export XDG_STATE_HOME="$fixture/local state"
mode=--check
# shellcheck source=scripts/lib/preferences.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/preferences.sh"

old_text="Developer's settings (local)"
/usr/bin/defaults write "$domain" Flag -boolean false
/usr/bin/defaults write "$domain" Count -string 2
/usr/bin/defaults write "$domain" Title -string "$old_text"
/usr/bin/defaults write "$domain" Items -array one two

set_preference "$domain" Flag boolean 1
[[ $changes == 1 && -z "$backup_dir" && $(/usr/bin/defaults read "$domain" Flag) == 0 ]]

mode=--apply
changes=0
set_preference "$domain" Flag boolean 1
set_preference "$domain" Count integer 2
set_preference "$domain" Title string "New title"
set_preference "$domain" NewKey float 0.55
[[ $changes == 4 && $(/usr/bin/defaults read-type "$domain" Count) == "Type is integer" ]]
undo="$backup_dir/undo.sh"
[[ -s "$undo" ]]

backup_dir=
changes=0
set_preference "$domain" Flag boolean 1
[[ $changes == 0 && -z "$backup_dir" ]]
if set_preference "$domain" Items string unsupported 2>"$fixture/error"; then
    echo "Unexpectedly replaced a collection" >&2
    exit 1
fi
grep -q 'Cannot safely back up type' "$fixture/error"
[[ $(/usr/bin/defaults read-type "$domain" Items) == "Type is array" ]]

touch "$fixture/blocked"
if XDG_STATE_HOME="$fixture/blocked" set_preference "$domain" Flag boolean 0 2>"$fixture/error"; then
    echo "Applied a change without an undo script" >&2
    exit 1
fi
[[ $(/usr/bin/defaults read "$domain" Flag) == 1 ]]

/bin/bash "$undo"
[[ $(/usr/bin/defaults read "$domain" Flag) == 0 ]]
[[ $(/usr/bin/defaults read-type "$domain" Count) == "Type is string" ]]
[[ $(/usr/bin/defaults read "$domain" Title) == "$old_text" ]]
if /usr/bin/defaults read "$domain" NewKey >/dev/null 2>&1; then
    echo "Undo left a new key behind" >&2
    exit 1
fi
echo "PASS: read-only check, typed writes, repeat apply, unsupported types and undo"
