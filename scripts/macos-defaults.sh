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

backup_dir=
changes=0

set_preference() {
    local domain=$1 key=$2 type=$3 value=$4
    local current old_type='' missing=false write_value=$value
    if current=$(/usr/bin/defaults read "$domain" "$key" 2>/dev/null); then
        old_type=$(/usr/bin/defaults read-type "$domain" "$key")
        old_type=${old_type##* }
    else
        missing=true
        current='<unset>'
    fi

    if [[ "$current" == "$value" && "$old_type" == "$type" ]]; then
        printf 'OK     %s %s = %s\n' "$domain" "$key" "$value"
        return
    fi
    printf 'CHANGE %s %s: %s -> %s (%s)\n' "$domain" "$key" "$current" "$value" "$type"
    changes=$((changes + 1))
    [[ "$mode" == --apply ]] || return 0

    # Only scalars are expected. Stop before writing an unexpected value.
    if [[ "$missing" == false ]]; then
        case "$old_type" in
            boolean|integer|float|string) ;;
            *) echo "Cannot safely back up type: $old_type" >&2; exit 1 ;;
        esac
    fi
    if [[ -z "$backup_dir" ]]; then
        umask 077
        local state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/macos
        mkdir -p "$state_dir"
        backup_dir=$(mktemp -d "$state_dir/before-$(date +%Y%m%d-%H%M%S).XXXXXX")
        printf '#!/bin/bash\nset -euo pipefail\n# Restore only keys changed by this apply.\n' > "$backup_dir/undo.sh"
        printf 'Undo: rtk proxy bash %q\n' "$backup_dir/undo.sh"
    fi
    # Record recovery before each write, including removal of previously unset keys.
    if [[ "$missing" == true ]]; then
        printf 'if /usr/bin/defaults read %q %q >/dev/null 2>&1; then /usr/bin/defaults delete %q %q; fi\n' \
            "$domain" "$key" "$domain" "$key" >> "$backup_dir/undo.sh"
    else
        if [[ "$old_type" == boolean ]]; then
            if [[ "$current" == 1 ]]; then current=true; else current=false; fi
        fi
        printf '/usr/bin/defaults write %q %q -%s %q\n' \
            "$domain" "$key" "$old_type" "$current" >> "$backup_dir/undo.sh"
    fi
    if [[ "$type" == boolean ]]; then
        if [[ "$value" == 1 ]]; then write_value=true; else write_value=false; fi
    fi
    /usr/bin/defaults write "$domain" "$key" "-$type" "$write_value"
    current=$(/usr/bin/defaults read "$domain" "$key")
    old_type=$(/usr/bin/defaults read-type "$domain" "$key")
    if [[ "$current" != "$value" || "${old_type##* }" != "$type" ]]; then
        echo "Readback failed: $domain $key; use the undo script above." >&2
        exit 1
    fi
}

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
source "$(dirname "${BASH_SOURCE[0]}")/../rex/macos-defaults.sh"

if [[ "$mode" == --check ]]; then
    printf '%s preference(s) differ.\n' "$changes"
    [[ "$changes" -eq 0 ]]
else
    printf 'Applied %s preference(s). Restart affected apps or log out later to load changes.\n' "$changes"
fi
