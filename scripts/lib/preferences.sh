# shellcheck shell=bash
# The profile sets mode to --check or --apply before loading this file.
: "${mode:?Missing preference mode}"
changes=0
backup_dir=

# defaults reads booleans as 0/1 and expects false/true when writing.
preference_argument() {
    case "$1:$2" in
        boolean:0) printf false ;;
        boolean:1) printf true ;;
        *) printf '%s' "$2" ;;
    esac
}

record_preference_undo() {
    local domain=$1 key=$2 type=$3 value=$4
    case "$type" in
        unset|boolean|integer|float|string) ;;
        *) echo "Cannot safely back up type: $type" >&2; return 1 ;;
    esac

    if [[ -z "$backup_dir" ]]; then
        umask 077
        local state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/macos
        mkdir -p "$state_dir" || return 1
        backup_dir=$(mktemp -d "$state_dir/before-$(date +%Y%m%d-%H%M%S).XXXXXX") || return 1
        printf '#!/bin/bash\nset -euo pipefail\n# Restore only keys changed by this apply.\n' > "$backup_dir/undo.sh" || return 1
        printf 'Undo: rtk proxy bash %q\n' "$backup_dir/undo.sh"
    fi

    if [[ "$type" == unset ]]; then
        printf 'if /usr/bin/defaults read %q %q >/dev/null 2>&1; then /usr/bin/defaults delete %q %q; fi\n' \
            "$domain" "$key" "$domain" "$key" >> "$backup_dir/undo.sh"
    else
        printf '/usr/bin/defaults write %q %q -%s %q\n' \
            "$domain" "$key" "$type" "$(preference_argument "$type" "$value")" >> "$backup_dir/undo.sh"
    fi
}

set_preference() {
    local domain=$1 key=$2 type=$3 value=$4
    local current old_type=unset
    if current=$(/usr/bin/defaults read "$domain" "$key" 2>/dev/null); then
        old_type=$(/usr/bin/defaults read-type "$domain" "$key")
        old_type=${old_type##* }
    else
        current='<unset>'
    fi

    if [[ "$current" == "$value" && "$old_type" == "$type" ]]; then
        printf 'OK     %s %s = %s\n' "$domain" "$key" "$value"
        return
    fi
    printf 'CHANGE %s %s: %s -> %s (%s)\n' "$domain" "$key" "$current" "$value" "$type"
    changes=$((changes + 1))
    [[ "$mode" == --apply ]] || return 0

    record_preference_undo "$domain" "$key" "$old_type" "$current" || return 1
    /usr/bin/defaults write "$domain" "$key" "-$type" "$(preference_argument "$type" "$value")"
    current=$(/usr/bin/defaults read "$domain" "$key")
    old_type=$(/usr/bin/defaults read-type "$domain" "$key")
    if [[ "$current" != "$value" || "${old_type##* }" != "$type" ]]; then
        echo "Readback failed: $domain $key; use the undo script above." >&2
        return 1
    fi
}
