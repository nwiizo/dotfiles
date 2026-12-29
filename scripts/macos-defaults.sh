#!/bin/bash
# User preferences only; power management and app restarts stay explicit.
set -euo pipefail

mode=${1:---check}
case "$mode" in
    --check|--apply) ;;
    --help)
        echo "Usage: $0 [--check|--apply]"
        echo "Check development preferences, or apply with a private per-key undo script."
        exit 0
        ;;
    *) echo "Unknown option: $mode" >&2; exit 2 ;;
esac
if [[ $# -gt 1 ]]; then
    echo "Expected at most one option" >&2
    exit 2
fi
if [[ $(uname -s) != Darwin || $EUID -eq 0 ]]; then
    echo "Run as your normal macOS user, without sudo." >&2
    exit 2
fi

# shellcheck source=scripts/lib/preferences.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/preferences.sh"

# Show file identity and location, and search from the working directory.
set_preference NSGlobalDomain AppleShowAllExtensions boolean 1
set_preference com.apple.finder ShowPathbar boolean 1
set_preference com.apple.finder ShowStatusBar boolean 1
set_preference com.apple.finder FXDefaultSearchScope string SCcf

# Keep desktops in a stable order for terminal/editor/browser navigation.
set_preference com.apple.dock mru-spaces boolean 0

# Fast standard repeat, with enough initial delay to avoid accidental repeats.
set_preference NSGlobalDomain KeyRepeat integer 2
set_preference NSGlobalDomain InitialKeyRepeat integer 25

# Keep commands and identifiers literal in apps using macOS text services.
set_preference NSGlobalDomain NSAutomaticCapitalizationEnabled boolean 0
set_preference NSGlobalDomain NSAutomaticDashSubstitutionEnabled boolean 0
set_preference NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled boolean 0
set_preference NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled boolean 0
set_preference NSGlobalDomain NSAutomaticSpellingCorrectionEnabled boolean 0

# Expose folders in standard open/save panels.
set_preference NSGlobalDomain NSNavPanelExpandedStateForSaveMode boolean 1
set_preference NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 boolean 1

# shellcheck source=/dev/null
source "$(dirname "${BASH_SOURCE[0]}")/../config/rex/macos-defaults.sh"

if [[ "$mode" == --check ]]; then
    printf '%s preference(s) differ.\n' "$changes"
    [[ "$changes" -eq 0 ]]
else
    printf 'Applied %s preference(s). Restart affected apps or log out later to load changes.\n' "$changes"
fi
