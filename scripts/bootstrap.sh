#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required: https://brew.sh" >&2
  exit 1
fi

run_step() {
  local status
  "$@" || {
    status=$?
    printf 'Bootstrap stopped (exit %s). Failed command:' "$status" >&2
    printf ' %q' "$@" >&2
    printf '\n' >&2
    exit "$status"
  }
}

run_step brew bundle --file "$repo/Brewfile"
run_step cargo-binstall --no-confirm cargo-machete
run_step "$repo/scripts/link.sh"
run_step bash "$repo/scripts/install-rex-plugins.sh"
run_step bash "$repo/scripts/install-aside.sh"

if command -v fish >/dev/null 2>&1; then
  run_step fish "$repo/scripts/install-fish-plugins.fish"
else
  echo "Fish is missing from PATH. Skipped Fish plugins." >&2
fi

echo "Bootstrap complete."
