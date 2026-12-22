#!/usr/bin/env bash
# Installs the pinned Flutter (app/flutter-version.json) on 64-bit Linux, from Google's own
# release archive and only when its hash matches.
#
# Usage: scripts/install-flutter.sh [folder]
# The default folder is ~/.flutter-sdk. In CI it also puts `flutter` and `dart` on the PATH.
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(node -p 'require("./app/flutter-version.json").version')"
sha256="$(node -p 'require("./app/flutter-version.json").sha256')"
target="${1:-$HOME/.flutter-sdk}"

if [ "$(cat "$target/.foreman-app-version" 2>/dev/null)" != "$version" ]; then
  if [ -e "$target" ] && [ ! -e "$target/.foreman-app-version" ]; then
    echo "install-flutter: $target exists and this script did not make it; pass another folder" >&2
    exit 1
  fi
  archive="$(mktemp)"
  trap 'rm -f "$archive"' EXIT
  curl --fail --silent --show-error --location --retry 3 --output "$archive" \
    "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${version}-stable.tar.xz"
  echo "$sha256  $archive" | sha256sum --check --quiet
  rm -rf "$target"
  mkdir -p "$target"
  tar --extract --xz --file "$archive" --directory "$target" --strip-components=1 --no-same-owner
  "$target/bin/flutter" config --no-analytics >/dev/null
  echo "$version" >"$target/.foreman-app-version"
fi

if [ -n "${GITHUB_PATH:-}" ]; then echo "$target/bin" >>"$GITHUB_PATH"; fi
echo "Flutter $version is in $target/bin"
