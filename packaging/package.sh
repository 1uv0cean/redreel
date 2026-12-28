#!/bin/sh
# Builds target/RedReel.app and target/redreel-VERSION-arm64.zip.
# SIGN_ID="Developer ID Application: ..." signs for other Macs and NOTARY_PROFILE=name (from
# `xcrun notarytool store-credentials`) also notarizes. Without them the app is signed ad hoc.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
app=target/RedReel.app
zip=target/redreel-$version-arm64.zip

blood build redreel.main -o target/redreel --release
rm -rf "$app" "$zip"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp target/redreel "$app/Contents/MacOS/redreel"
sed "s/VERSION/$version/" packaging/Info.plist > "$app/Contents/Info.plist"
cp packaging/icon.icns LICENSE "$app/Contents/Resources/"
# The binary contains Blood's runtime and packages.
blood_home=$(dirname "$(readlink -f "$(command -v blood)")")
for f in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do cp "$blood_home/$f" "$app/Contents/Resources/Blood-$f"; done

if [ -n "${SIGN_ID:-}" ]; then codesign --force --options runtime --timestamp --sign "$SIGN_ID" "$app"
else codesign --force --sign - "$app"; fi
codesign --verify --strict "$app"

if [ -n "${NOTARY_PROFILE:-}" ]; then
  ditto -c -k --keepParent "$app" "$zip"
  xcrun notarytool submit "$zip" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$app"
  rm "$zip"
fi
ditto -c -k --norsrc --keepParent "$app" "$zip"
shasum -a 256 "$zip"
