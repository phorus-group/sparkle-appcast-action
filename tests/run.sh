#!/bin/bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d "$here/work.XXXXXX")"
trap 'rm -rf "$work"' EXIT
fail=0
version=2.10.1
sha256=1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27

check() {
  local name="$1"
  shift
  if "$@"; then echo "ok   $name"; else echo "FAIL $name"; fail=1; fi
}

openssl genpkey -algorithm ed25519 -out "$work/key.pem"
key="$(openssl pkey -in "$work/key.pem" -outform DER | tail -c 32 | base64)"
public_key="$(openssl pkey -in "$work/key.pem" -pubout -outform DER | tail -c 32 | base64)"

app="$work/app/Fixture.app/Contents"
mkdir -p "$app/MacOS" "$work/archives"
printf '#!/bin/sh\n' > "$app/MacOS/Fixture"
chmod +x "$app/MacOS/Fixture"
cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>Fixture</string>
  <key>CFBundleIdentifier</key><string>test.fixture</string>
  <key>CFBundleName</key><string>Fixture</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>2026.12.1</string>
  <key>CFBundleVersion</key><string>2026.12.1</string>
  <key>SUPublicEDKey</key><string>$public_key</string>
</dict></plist>
PLIST
ditto -c -k --keepParent "$work/app/Fixture.app" "$work/archives/Fixture-2026.12.1.zip"

SPARKLE_VERSION="$version" SPARKLE_SHA256="$sha256" ARCHIVES_DIR="$work/archives" WORK_DIR="$work/sparkle" \
  DOWNLOAD_URL_PREFIX="https://example.com/download/" SPARKLE_PRIVATE_KEY="$key" "$here/../scripts/appcast.sh" > /dev/null
check "the appcast names the version" grep -q "<sparkle:version>2026.12.1</sparkle:version>" "$work/archives/appcast.xml"
check "the enclosure is signed" grep -q 'sparkle:edSignature="' "$work/archives/appcast.xml"
check "the download URL has the prefix" grep -q 'url="https://example.com/download/Fixture-2026.12.1.zip"' "$work/archives/appcast.xml"

if SPARKLE_VERSION="$version" SPARKLE_SHA256=0000 ARCHIVES_DIR="$work/archives" WORK_DIR="$work/sparkle" \
  SPARKLE_PRIVATE_KEY="$key" "$here/../scripts/appcast.sh" > /dev/null 2>&1; then
  check "a wrong Sparkle SHA-256 fails the script" false
else
  check "a wrong Sparkle SHA-256 fails the script" true
fi

exit "$fail"
