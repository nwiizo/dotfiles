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

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
package="Mozkey_v${version}_macos_universal.pkg"
curl -fLsS --retry 2 -o "$package" "https://github.com/koyasi777/mozkey/releases/download/v$version/$package"
printf '%s  %s\n' "$sha256" "$package" | shasum -a 256 -c -
sudo /usr/sbin/installer -pkg "$package" -target /
echo 'Log out and back in, then select ひらがな（Mozkey） in the input menu.'
