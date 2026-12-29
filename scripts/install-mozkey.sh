#!/usr/bin/env bash
set -euo pipefail

version=1.2.0
sha256=6983a9f813f00e434ef6a1f54147fdecf87ee11a85ca2b39bf31a7e613b5f384
app='/Library/Input Methods/Mozc.app'

if [[ -e "$app" ]]; then
  info=$(plutil -extract CFBundleGetInfoString raw -o - "$app/Contents/Info.plist")
  case "$info" in
    Mozkey\ *) echo "Already installed: $info"; exit 0 ;;
    *) echo "Another input method occupies $app. Review it before installing Mozkey." >&2; exit 1 ;;
  esac
fi

# shellcheck source=scripts/lib/releases.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/releases.sh"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
package="Mozkey_v${version}_macos_universal.pkg"
download_verified_release koyasi777/mozkey "v$version" "$package" "$sha256"
sudo /usr/sbin/installer -pkg "$package" -target /
echo 'Log out and back in, then select ひらがな（Mozkey） in the input menu.'
