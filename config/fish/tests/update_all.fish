# Run with: fish --no-config config/fish/tests/update_all.fish
# All updater and Codex processes are test doubles. No network or account access.
set -l fish_dir (path resolve (path dirname (status filename))/..)
set -gx UPDATE_ALL_TEST_FISH (status fish-path)
set -gx UPDATE_ALL_TEST_DIR (mktemp -d)
or exit 1

function cleanup_update_all_test --on-event fish_exit
    rm -rf -- "$UPDATE_ALL_TEST_DIR"
end

function check --argument-names label
    if not $argv[2..]
        echo "FAIL: $label" >&2
        cat "$UPDATE_ALL_TEST_DIR/output" >&2
        exit 1
    end
end

mkdir -p "$UPDATE_ALL_TEST_DIR/bin" "$UPDATE_ALL_TEST_DIR/tmp"
cp "$fish_dir/tests/fixtures/update_all-command" "$UPDATE_ALL_TEST_DIR/command"
chmod +x "$UPDATE_ALL_TEST_DIR/command"
for name in fish mktemp date brew mise codex nvim pipx sudo npm rustup claude cargo-install-update cargo uv mas gem
    ln -s "$UPDATE_ALL_TEST_DIR/command" "$UPDATE_ALL_TEST_DIR/bin/$name"
end
ln -s (command -s jq) "$UPDATE_ALL_TEST_DIR/bin/jq"
set -gx PATH "$UPDATE_ALL_TEST_DIR/bin" /usr/bin /bin /usr/sbin /sbin
set -gx TMPDIR "$UPDATE_ALL_TEST_DIR/tmp"
set -g fish_function_path "$fish_dir/functions" $fish_function_path
set -e UPDATE_ALL_CODEX_ACTIVE

set -l skips --no-claude --no-rust --no-nvim --no-mason --no-fisher --no-npm --no-cargo --no-go --no-uv --no-pipx --no-gem --no-mas

set -gx UPDATE_ALL_TEST_OUTDATED_EXIT 6
set -gx UPDATE_ALL_TEST_SUDO_EXIT 1
update_all --no-codex --no-mise --verbose $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
check 'failed cask query fails the update' test $status -eq 1
check 'cask query exit code is kept' grep -qx 6 "$TMPDIR"/*/homebrew.status
check 'cask query error is visible' grep -q 'cask list unavailable' "$UPDATE_ALL_TEST_DIR/output"
check 'unknown cask state is not reported as current' test (count (grep 'casks are up to date' "$UPDATE_ALL_TEST_DIR/output")) -eq 0
set -e UPDATE_ALL_TEST_OUTDATED_EXIT UPDATE_ALL_TEST_SUDO_EXIT
rm -rf "$TMPDIR"/*
echo 'PASS: failed cask queries remain visible'

update_all --no-brew --no-go --no-fisher --no-mason --with-mas --no-codex >"$UPDATE_ALL_TEST_DIR/output" 2>&1
check 'standard updater commands succeed' test $status -eq 0
check mise grep -qx upgrade "$UPDATE_ALL_TEST_DIR/mise.calls"
check 'Claude CLI' grep -qx update "$UPDATE_ALL_TEST_DIR/claude.calls"
check Rust grep -qx update "$UPDATE_ALL_TEST_DIR/rustup.calls"
check npm grep -qx 'update -g' "$UPDATE_ALL_TEST_DIR/npm.calls"
check 'cargo uses locked binaries' grep -qx 'install-update -a --locked' "$UPDATE_ALL_TEST_DIR/cargo.calls"
check uv grep -qx 'tool upgrade --all' "$UPDATE_ALL_TEST_DIR/uv.calls"
check 'Mac App Store opt-in' grep -qx upgrade "$UPDATE_ALL_TEST_DIR/mas.calls"
check 'RubyGems updates in order' test (string join , <"$UPDATE_ALL_TEST_DIR/gem.calls") = 'update --system,update'
check 'Neovim keeps the sync command in one argument' grep -Fqx '+Lazy! sync' "$UPDATE_ALL_TEST_DIR/nvim.calls"
echo 'PASS: standard updater arguments'

for mode in default --non-interactive --parallel
    set -l mode_args $mode
    if test "$mode" = default
        set mode_args
    end
    set -gx UPDATE_ALL_TEST_BREW_CASK_PENDING 1
    for sudo_exit in 1 0
        set -gx UPDATE_ALL_TEST_SUDO_EXIT $sudo_exit
        rm -f "$UPDATE_ALL_TEST_DIR/sudo-authorized" "$UPDATE_ALL_TEST_DIR/cask-updated" "$UPDATE_ALL_TEST_DIR/formulae-updated"
        update_all $mode_args --verbose --no-codex --no-mise $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
        check "$mode upgrades formulae when sudo exits $sudo_exit" test $status -eq 0
        check "$mode applies formula updates" test -f "$UPDATE_ALL_TEST_DIR/formulae-updated"
        if test $sudo_exit -eq 0
            check "$mode upgrades casks after sudo validation" test -f "$UPDATE_ALL_TEST_DIR/cask-updated"
        else
            check "$mode avoids cask updates without sudo" test ! -f "$UPDATE_ALL_TEST_DIR/cask-updated"
            check "$mode identifies pending casks" grep -q 'casks skipped.*obs' "$UPDATE_ALL_TEST_DIR/output"
        end
    end
    set -e UPDATE_ALL_TEST_BREW_CASK_PENDING UPDATE_ALL_TEST_SUDO_EXIT
    rm -f "$UPDATE_ALL_TEST_DIR/sudo-authorized"
    echo "PASS: $mode checks sudo before cask upgrades"
end

for mode in default --non-interactive --parallel
    set -l mode_args $mode
    if test "$mode" = default
        set mode_args
    end
    set -gx UPDATE_ALL_TEST_BREW_UNLINKED 1
    rm -f "$UPDATE_ALL_TEST_DIR/unlinked-updated" "$UPDATE_ALL_TEST_DIR/brew.calls" "$UPDATE_ALL_TEST_DIR/formulae-updated"
    update_all $mode_args --no-codex --no-mise $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode upgrades unlinked formulae without replacing npm binaries" test $status -eq 0
    check "$mode updates only outdated unpinned non-keg-only unlinked formulae" test -f "$UPDATE_ALL_TEST_DIR/unlinked-updated"
    check "$mode still upgrades other packages" test -f "$UPDATE_ALL_TEST_DIR/formulae-updated"

    set -gx UPDATE_ALL_TEST_BREW_INSTALL_EXIT 5
    rm -f "$UPDATE_ALL_TEST_DIR/unlinked-updated" "$UPDATE_ALL_TEST_DIR/brew.calls"
    update_all $mode_args --no-codex --no-mise $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode preserves unlinked install failure" grep -qx 5 "$TMPDIR"/*/homebrew.status
    check "$mode does not upgrade after failed unlinked install" test (count (grep '^upgrade' "$UPDATE_ALL_TEST_DIR/brew.calls")) -eq 0
    set -e UPDATE_ALL_TEST_BREW_INSTALL_EXIT UPDATE_ALL_TEST_BREW_UNLINKED
    rm -rf "$TMPDIR"/*

    for metadata in fail malformed
        set -gx UPDATE_ALL_TEST_BREW_INFO $metadata
        rm -f "$UPDATE_ALL_TEST_DIR/brew.calls"
        update_all $mode_args --no-codex --no-mise $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
        check "$mode rejects $metadata formula metadata" test $status -eq 1
        check "$mode does not upgrade with $metadata formula metadata" test (count (grep '^upgrade' "$UPDATE_ALL_TEST_DIR/brew.calls")) -eq 0
        rm -rf "$TMPDIR"/*
    end
    set -e UPDATE_ALL_TEST_BREW_INFO
    rm -f "$UPDATE_ALL_TEST_DIR/brew.calls"
    update_all $mode_args --no-codex --no-mise $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode handles no unlinked updates" test $status -eq 0
    check "$mode skips empty install" test (count (grep '^install' "$UPDATE_ALL_TEST_DIR/brew.calls")) -eq 0
    echo "PASS: $mode preserves unlinked formulae and preflight failures"
end

set -l pipx_skips --no-brew --no-mise (string match -v -- --no-pipx $skips)
printf '%s\n' 'caller input must not reach a non-interactive updater' >"$UPDATE_ALL_TEST_DIR/input"
for mode in default --non-interactive --parallel
    set -l mode_args $mode
    if test "$mode" = default
        set mode_args
    end
    for input in data closed
        rm -f "$UPDATE_ALL_TEST_DIR/pipx.calls"
        set -l code
        if test "$input" = data
            update_all $mode_args --no-codex $pipx_skips <"$UPDATE_ALL_TEST_DIR/input" >"$UPDATE_ALL_TEST_DIR/output" 2>&1
            set code $status
        else
            update_all $mode_args --no-codex $pipx_skips <&- >"$UPDATE_ALL_TEST_DIR/output" 2>&1
            set code $status
        end
        check "$mode with $input stdin succeeds" test $code -eq 0
        check "$mode with $input stdin runs pipx" test -f "$UPDATE_ALL_TEST_DIR/pipx.calls"
        check "$mode with $input stdin disables prompts" grep -qx 0 "$UPDATE_ALL_TEST_DIR/pipx.interactive"
        check "$mode with $input stdin skips Codex" test ! -f "$UPDATE_ALL_TEST_DIR/codex.calls"
        check "$mode with $input stdin removes success logs" test (count "$TMPDIR"/*) -eq 0
    end
    echo "PASS: $mode isolates updater stdin from caller input and closed descriptors"
end

if isatty stdin; and isatty stdout
    update_all --no-codex $pipx_skips
    check 'terminal updater keeps interactive stdin' test $status -eq 0
    check 'terminal updater enables prompts' grep -qx 1 "$UPDATE_ALL_TEST_DIR/pipx.interactive"
    echo 'PASS: terminal updater keeps interactive stdin'

    set -gx UPDATE_ALL_TEST_BREW_CASK_PENDING 1
    rm -f "$UPDATE_ALL_TEST_DIR/cask-updated" "$UPDATE_ALL_TEST_DIR/sudo.calls"
    update_all --no-codex --no-mise $skips
    check 'terminal updater allows cask authentication' test $status -eq 0
    check 'terminal updater applies cask updates' test -f "$UPDATE_ALL_TEST_DIR/cask-updated"
    check 'terminal updater does not require cached sudo credentials' test ! -f "$UPDATE_ALL_TEST_DIR/sudo.calls"
    set -e UPDATE_ALL_TEST_BREW_CASK_PENDING
    echo 'PASS: terminal updater allows cask authentication'
end

for mode in default --non-interactive --parallel
    set -l mode_args $mode
    if test "$mode" = default
        set mode_args
    end
    set -gx UPDATE_ALL_TEST_BREW_EXIT 7
    set -gx UPDATE_ALL_TEST_MISE_EXIT 8
    set -gx UPDATE_ALL_TEST_CLEANUP_EXIT 0
    set -gx UPDATE_ALL_TEST_CODEX_EXIT 0
    rm -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    set -l code $status
    check "$mode preserves updater failure" test $code -eq 1
    check "$mode invokes Codex" test -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    check "$mode invokes Codex once" test (count (cat "$UPDATE_ALL_TEST_DIR/codex.calls")) -eq 1
    check "$mode runs Codex from the dotfiles root" grep -Fxq (path resolve "$fish_dir/../..") "$UPDATE_ALL_TEST_DIR/codex.args"
    check "$mode includes Homebrew failure" grep -q '^失敗した更新: .*Homebrew' "$UPDATE_ALL_TEST_DIR/codex.args"
    check "$mode includes mise failure" grep -q '^失敗した更新: .*mise' "$UPDATE_ALL_TEST_DIR/codex.args"
    check "$mode prevents recursive handoff" grep -qx 1 "$UPDATE_ALL_TEST_DIR/codex.guard"
    check "$mode uses non-interactive Codex" grep -qx exec "$UPDATE_ALL_TEST_DIR/codex.args"
    check "$mode keeps failure logs" test (count "$TMPDIR"/*/homebrew.log) -eq 1
    check "$mode keeps failure status" grep -qx 7 "$TMPDIR"/*/homebrew.status
    rm -rf "$TMPDIR"/*

    rm -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    update_all $mode_args --no-codex $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode opt-out returns failure" test $status -eq 1
    check "$mode opt-out skips Codex" test ! -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    rm -rf "$TMPDIR"/*

    set -gx UPDATE_ALL_CODEX_ACTIVE 1
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode recursive invocation returns failure" test $status -eq 1
    check "$mode recursion skips Codex" test ! -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    set -e UPDATE_ALL_CODEX_ACTIVE
    rm -rf "$TMPDIR"/*

    set -gx UPDATE_ALL_TEST_BREW_EXIT 0
    set -gx UPDATE_ALL_TEST_MISE_EXIT 0
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode success returns zero" test $status -eq 0
    check "$mode success skips Codex" test ! -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    check "$mode success removes logs" test (count "$TMPDIR"/*) -eq 0

    set -gx UPDATE_ALL_TEST_CLEANUP_EXIT 9
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode cleanup failure returns failure" test $status -eq 1
    check "$mode cleanup failure invokes Codex" test -f "$UPDATE_ALL_TEST_DIR/codex.calls"
    check "$mode cleanup output is logged" grep -qx 'cleanup output' "$TMPDIR"/*/homebrew-cleanup.log
    check "$mode cleanup status is logged" grep -qx 9 "$TMPDIR"/*/homebrew-cleanup.status
    rm -rf "$TMPDIR"/*

    set -gx UPDATE_ALL_TEST_CODEX_EXIT 42
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode Codex failure preserves updater exit" test $status -eq 1
    check "$mode Codex failure is visible" grep -q 'Codex.*42' "$UPDATE_ALL_TEST_DIR/output"
    rm -rf "$TMPDIR"/*

    rm "$UPDATE_ALL_TEST_DIR/bin/codex" "$UPDATE_ALL_TEST_DIR/codex.calls"
    update_all $mode_args $skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
    check "$mode missing Codex preserves updater exit" test $status -eq 1
    check "$mode missing Codex is visible" grep -q 'codex.*not found' "$UPDATE_ALL_TEST_DIR/output"
    check "$mode missing Codex keeps logs" test (count "$TMPDIR"/*/homebrew.log) -eq 1
    ln -s "$UPDATE_ALL_TEST_DIR/command" "$UPDATE_ALL_TEST_DIR/bin/codex"
    rm -rf "$TMPDIR"/*
    echo "PASS: $mode failure handoff, opt-out, recursion, success, cleanup, and Codex errors"
end

set -gx UPDATE_ALL_TEST_CODEX_EXIT 0
set -gx UPDATE_ALL_TEST_TIMEOUT 1
set -l timeout_skips (string match -v -- --no-nvim $skips)
update_all --parallel --no-brew --no-mise $timeout_skips >"$UPDATE_ALL_TEST_DIR/output" 2>&1
check 'parallel timeout returns failure' test $status -eq 1
check 'parallel timeout keeps exit 124' grep -qx 124 "$TMPDIR"/*/nvim.status
check 'parallel timeout explains the failure' grep -q 'timed out after 900s' "$TMPDIR"/*/nvim.log
check 'parallel timeout is sent to Codex' grep -q '^失敗した更新: Neovim plugins' "$UPDATE_ALL_TEST_DIR/codex.args"
set -e UPDATE_ALL_TEST_TIMEOUT
echo 'PASS: parallel updater timeout'

mkdir "$UPDATE_ALL_TEST_DIR/direct"
__update_all_codex "$UPDATE_ALL_TEST_DIR/direct" 1 Homebrew
check 'direct handoff succeeds' test $status -eq 0
check 'guard does not leak into the caller' test "$UPDATE_ALL_CODEX_ACTIVE" != 1
if isatty stdin; and isatty stdout
    check 'terminal handoff uses interactive approval' grep -qx on-request "$UPDATE_ALL_TEST_DIR/codex.args"
    check 'terminal handoff does not use exec' test (count (grep -x exec "$UPDATE_ALL_TEST_DIR/codex.args")) -eq 0
    echo 'PASS: interactive Codex handoff'
else
    check 'redirected terminal handoff uses exec' grep -qx exec "$UPDATE_ALL_TEST_DIR/codex.args"
    echo 'PASS: non-terminal Codex fallback'
end
