#!/bin/bash
set -euo pipefail

archives="$(cd "$ARCHIVES_DIR" && pwd)"
work="${WORK_DIR:-$(mktemp -d)}"
mkdir -p "$work"
url="https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE_VERSION/Sparkle-$SPARKLE_VERSION.tar.xz"
archive="$work/Sparkle-$SPARKLE_VERSION.tar.xz"

if [ ! -f "$archive" ]; then
  curl -fsSL --retry 3 -o "$archive.part" "$url"
  mv "$archive.part" "$archive"
fi
actual="$(shasum -a 256 "$archive" | cut -d' ' -f1)"
if [ "$actual" != "$SPARKLE_SHA256" ]; then
  echo "SHA-256 of Sparkle $SPARKLE_VERSION is $actual, expected $SPARKLE_SHA256" >&2
  exit 1
fi
mkdir -p "$work/sparkle"
tar -xJf "$archive" -C "$work/sparkle"

options=(--ed-key-file -)
if [ -n "${DOWNLOAD_URL_PREFIX:-}" ]; then
  options+=(--download-url-prefix "$DOWNLOAD_URL_PREFIX")
fi
printf '%s' "$SPARKLE_PRIVATE_KEY" | "$work/sparkle/bin/generate_appcast" "${options[@]}" "$archives"
test -s "$archives/appcast.xml"
