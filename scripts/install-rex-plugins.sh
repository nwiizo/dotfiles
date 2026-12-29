#!/usr/bin/env bash
set -euo pipefail

config="$HOME/.config/rex"
plugins="$config/plugins"
if [[ ! -L "$config/init.lua" || ! -f "$config/init.lua" ||
      ! -L "$config/rexdiff.lua" || ! -f "$config/rexdiff.lua" ||
      ! -f "$config/prefix.lua" ]]; then
  echo "Missing or broken Rex settings in $config. Run scripts/link.sh --rex-only." >&2
  exit 1
fi

case "$(uname -sm)" in
  "Darwin arm64")
    arch=arm64
    diff_sha=1e00875af662d294e618159e1c741d2c9da9d5ec3066ee3b6a0417faddfe1a62
    fingers_sha=7e1de9f238d82a3cf1bb2a1ae8273c2819ddb46ee99243a8e6a15b0d59568ef2
    ;;
  "Darwin x86_64")
    arch=amd64
    diff_sha=2580f7640a69d85150580f916fe14d6daf1a8afbebaeb3688320ad875e460604
    fingers_sha=bb6ff96af4f9e8b39b3e3e5192ed14d74adf6d08ebd2f1425a7e438087d9aab4
    ;;
  *) echo "Rex plugins require macOS on Apple Silicon or Intel." >&2; exit 1 ;;
esac

# shellcheck source=scripts/lib/releases.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/releases.sh"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"

extract_plugin() {
  local repo="$1" tag="$2" digest="$3" archive
  archive="${repo##*/}-$tag-darwin-$arch.tar.gz"
  download_verified_release "$repo" "$tag" "$archive" "$digest" || return
  tar -xzf "$archive"
}

extract_plugin rednafi/rexdiff v0.5.3 "$diff_sha"
extract_plugin xeind/rex-fingers v0.7.0 "$fingers_sha"

mkdir -p "$plugins/rexdiff" "$plugins/rex-fingers/bin" "$plugins/rex-fingers/lua/rex-fingers"
install -m 755 rexdiff "$plugins/rexdiff/rexdiff"
install -m 644 LICENSE README.md "$plugins/rexdiff/"
install -m 755 rex-fingers/bin/rex-fingers "$plugins/rex-fingers/bin/"
install -m 644 rex-fingers/lua/rex-fingers/init.lua "$plugins/rex-fingers/lua/rex-fingers/"
install -m 644 rex-fingers/LICENSE rex-fingers/README.md "$plugins/rex-fingers/"
"$plugins/rexdiff/rexdiff" install
