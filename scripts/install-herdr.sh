#!/usr/bin/env bash
set -euo pipefail

install_plugins=true
case "${1:-}" in
  "") ;;
  --integrations-only) install_plugins=false ;;
  --help|-h)
    echo "Usage: install-herdr.sh [--integrations-only]"
    exit 0
    ;;
  *)
    echo "Usage: install-herdr.sh [--integrations-only]" >&2
    exit 2
    ;;
esac
if [[ $# -gt 1 ]]; then
  echo "Usage: install-herdr.sh [--integrations-only]" >&2
  exit 2
fi

if ! command -v herdr >/dev/null 2>&1; then
  echo "Herdr is required; install the repository Brewfile first." >&2
  exit 1
fi

for client in claude codex copilot; do
  if command -v "$client" >/dev/null 2>&1; then
    if [[ "$client" == copilot && ! -d "${COPILOT_HOME:-$HOME/.copilot}" ]]; then
      echo "Skipping Herdr integration: initialize Copilot's config directory first."
      continue
    fi
    herdr integration install "$client"
  else
    echo "Skipping Herdr integration: $client is not installed."
  fi
done

if [[ "$install_plugins" == false ]]; then
  exit 0
fi

plugins="$(herdr plugin list --json)"
jq -e '.result.plugins | type == "array"' <<<"$plugins" >/dev/null

install_plugin() {
  local id="$1" source="$2"
  if jq -e --arg id "$id" '.result.plugins | any(.plugin_id == $id)' \
      <<<"$plugins" >/dev/null; then
    echo "Keeping installed Herdr plugin: $id"
  else
    herdr plugin install "$source" --yes
  fi
}

# Omitting --ref lets Herdr's bulk updater follow each default branch.
install_plugin herdr-file-viewer smarzban/herdr-file-viewer
install_plugin examples.github-link-preview ogulcancelik/herdr-plugin-examples/github-link-preview
install_plugin persiyanov.reviewr persiyanov/herdr-reviewr
install_plugin annotate plannotator/herdr-annotate
install_plugin shibayu36.equalize-panes shibayu36/herdr-equalize-panes
