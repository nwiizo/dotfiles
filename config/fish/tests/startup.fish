# Run with: fish --no-config config/fish/tests/startup.fish
function fail --argument-names message
    echo "FAIL: $message" >&2
    exit 1
end

if contains -- --child $argv
    test "$XDG_CONFIG_HOME/fish" = "$__fish_config_dir"; or fail 'XDG config directory changed'
    test "$XDG_CACHE_HOME" = "$fixture/cache"; or fail 'XDG cache directory changed'
    test "$XDG_DATA_HOME" = "$fixture/data"; or fail 'XDG data directory changed'
    test "$XDG_STATE_HOME" = "$fixture/state"; or fail 'XDG state directory changed'
    set -q local_config_loaded; or fail 'local.fish was skipped'
    test "$KUBECONFIG" = "$fixture/a:$fixture/b"; or fail 'kubeconfig list changed'
    test (count (string match -- /opt/homebrew/share/man $MANPATH)) -eq 1; or fail 'unexpected MANPATH'
    test (count (string match -- /opt/homebrew/share/info $INFOPATH)) -eq 1; or fail 'unexpected INFOPATH'
    if status is-interactive
        test "$CARAPACE_EXCLUDES" = git,wt; or fail 'unexpected Carapace exclusions'
        complete -C 'git stat' | string match -qr '^status(\t|$)'; or fail 'Git completion missing'
        functions -q wt; or fail 'Worktrunk wrapper missing'
        complete -C 'wt switch --cre' | string match -qr '^--create(\t|$)'; or fail 'Worktrunk completion missing'
        wt switch topic; or fail 'switching worktrees failed'
        test "$PWD" -ef "$fixture/topic tree"; or fail 'shell did not enter the selected worktree'
    else
        contains -- "$XDG_DATA_HOME/mise/shims" $PATH; or fail 'mise shims missing from PATH'
        functions -q wt; and fail 'Worktrunk wrapper loaded in a script'
    end
    exit 0
end

set -l repo (path resolve (path dirname (status filename))/../../..)
set -l test_file (path resolve (status filename))
set -gx fixture (mktemp -d); or exit 1
function cleanup --on-event fish_exit
    command rm -rf -- "$fixture"
end

mkdir -p "$fixture/config/fish" "$fixture/home" "$fixture/data/mise/shims"; or exit 1
ln -s "$repo/config/fish/config.fish" "$repo/config/fish/functions" "$repo/config/fish/conf.d" "$fixture/config/fish/"; or exit 1
echo 'set -g local_config_loaded 1' >"$fixture/config/fish/local.fish"
set -l isolated env -i HOME="$fixture/home" fixture="$fixture" TERM=xterm-256color PATH=/usr/bin:/bin \
    XDG_CONFIG_HOME="$fixture/config" XDG_CACHE_HOME="$fixture/cache" \
    XDG_DATA_HOME="$fixture/data" XDG_STATE_HOME="$fixture/state" KUBECONFIG="$fixture/a:$fixture/b" \
    MANPATH=/opt/homebrew/share/man: INFOPATH=/opt/homebrew/share/info:

cd "$fixture"; or exit 1
$isolated (command -s git) init --quiet -b main repo; or exit 1
cd repo; or exit 1
$isolated (command -s git) -c user.name=Test -c user.email=test@example.invalid commit --quiet --allow-empty -m fixture; or exit 1
$isolated (command -s git) worktree add --quiet -b topic "$fixture/topic tree"; or exit 1
$isolated (status fish-path) "$test_file" --child; or exit 1
$isolated (status fish-path) --private -ic 'source "$argv[1]" --child' -- "$test_file"; or exit 1
echo 'PASS: shell startup, search paths and Worktrunk switching'
