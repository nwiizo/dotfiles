# Homebrew installs a vendor hook with the same basename. Keep full activation
# for interactive shells and use shims for scripts and agent commands.
if status is-interactive
    if type -q mise
        __nwiizo_cached_init mise mise activate fish
    end
else
    set -l shims "$HOME/.local/share/mise/shims"
    test -n "$XDG_DATA_HOME"; and set shims "$XDG_DATA_HOME/mise/shims"
    test -n "$MISE_DATA_DIR"; and set shims "$MISE_DATA_DIR/shims"
    test -n "$MISE_SHIMS_DIR"; and set shims "$MISE_SHIMS_DIR"
    fish_add_path --path "$shims"
end
