#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-install-test.XXXXXX")"
trap 'rm -rf -- "$fixture"' EXIT
bin="$fixture/bin"
checkout="$fixture/test checkout"
export HOME="$fixture/home" TMPDIR="$fixture/tmp"
mkdir -p "$bin" "$checkout/scripts" "$HOME/.config/rex" "$TMPDIR"
export PATH="$bin:/usr/bin:/bin"
log="$fixture/output"

fail() {
  echo "FAIL: $*" >&2
  cat "$log" >&2
  exit 1
}

# Exercise the real entrypoints with local commands in place of network,
# package managers and privileged installation.
ln -s /usr/bin/false "$bin/curl"
ln -s /usr/bin/false "$bin/sudo"
ln -s /usr/bin/true "$bin/brew"
ln -s /usr/bin/false "$bin/cargo-binstall"
ln -s /usr/bin/true "$bin/fish"
cp "$repo/scripts/bootstrap.sh" "$checkout/scripts/"
ln -s /usr/bin/true "$checkout/scripts/link.sh"
touch "$checkout/scripts/install-rex-plugins.sh" "$checkout/scripts/install-aside.sh"

if "$checkout/scripts/bootstrap.sh" >"$log" 2>&1; then
  fail "bootstrap ignored a failed dependency"
else
  [[ $? -eq 1 ]] || fail "bootstrap changed the failing exit code"
fi
grep -Fq 'cargo-binstall --no-confirm cargo-machete' "$log" || fail "missing failed command"
rm "$bin/cargo-binstall"
ln -s /usr/bin/true "$bin/cargo-binstall"
"$checkout/scripts/bootstrap.sh" >"$log" 2>&1
grep -Fq 'Bootstrap complete.' "$log" || fail "bootstrap did not finish"
echo "PASS: bootstrap failure and successful retry"

export ASIDE_CLI_BIN_DIR="$fixture/custom bin"
mkdir -p "$ASIDE_CLI_BIN_DIR"
ln -s /bin/echo "$ASIDE_CLI_BIN_DIR/aside"
bash "$repo/scripts/install-aside.sh" >"$log" 2>&1
grep -Fxq -- '--version' "$log" || fail "existing Aside CLI was not checked"
echo "PASS: existing Aside CLI at a custom path"

"$repo/scripts/link.sh" --rex-only >"$log"
rm "$HOME/.config/rex/init.lua"
ln -s "$fixture/missing.lua" "$HOME/.config/rex/init.lua"
if bash "$repo/scripts/install-rex-plugins.sh" >"$log" 2>&1; then
  fail "Rex accepted a broken configuration link"
fi
grep -Fq 'scripts/link.sh --rex-only' "$log" || fail "broken Rex link reached the download step"
echo "PASS: Rex checks linked settings before downloading"

# A successful curl stand-in leaves the prewritten file for the real shasum.
# shellcheck source=scripts/lib/releases.sh
source "$repo/scripts/lib/releases.sh"
cd "$TMPDIR"
printf 'release data' >asset
digest="$(shasum -a 256 asset)"
digest="${digest%% *}"
if download_verified_release owner/project v1 asset "$digest" >"$log" 2>&1; then
  fail "a failed download reused an old file"
fi
rm "$bin/curl"
ln -s /usr/bin/true "$bin/curl"
download_verified_release owner/project v1 asset "$digest" >"$log" 2>&1
printf 'damaged' >asset
if download_verified_release owner/project v1 asset "$digest" >"$log" 2>&1; then
  fail "a damaged release passed verification"
fi
echo "PASS: download failure, matching digest and damaged asset"
