# shellcheck shell=bash
# Call from an empty temporary directory with a pinned digest from the installer.
download_verified_release() {
  local repo="$1" tag="$2" asset="$3" sha256="$4"
  curl -fLsS --retry 2 -o "$asset" "https://github.com/$repo/releases/download/$tag/$asset" || return
  printf '%s  %s\n' "$sha256" "$asset" | shasum -a 256 -c -
}
