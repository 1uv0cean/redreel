#!/bin/sh
# Builds target/RedReel.app and target/redreel-VERSION-arm64.zip.
# TEAM_ID=... signs it with Developer ID and notarizes it, through the account signed in to Xcode.
# Without it the app is signed ad hoc.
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

codesign --force --options runtime --sign - "$app"

if [ -n "${TEAM_ID:-}" ]; then
  # Xcode signs in Apple's cloud, so no certificate or password is needed on this Mac.
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  archive=$work/RedReel.xcarchive
  mkdir -p "$archive/Products/Applications"
  cp -R "$app" "$archive/Products/Applications/"
  cat > "$archive/Info.plist" <<EOF
<plist version="1.0"><dict>
<key>ArchiveVersion</key><integer>2</integer>
<key>CreationDate</key><date>$(date -u +%Y-%m-%dT%H:%M:%SZ)</date>
<key>Name</key><string>RedReel</string>
<key>SchemeName</key><string>RedReel</string>
<key>ApplicationProperties</key><dict>
<key>ApplicationPath</key><string>Applications/RedReel.app</string>
<key>Architectures</key><array><string>arm64</string></array>
<key>CFBundleIdentifier</key><string>io.github.1uv0cean.redreel</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>SigningIdentity</key><string>-</string>
<key>Team</key><string>$TEAM_ID</string>
</dict></dict></plist>
EOF
  cat > "$work/export.plist" <<EOF
<plist version="1.0"><dict>
<key>method</key><string>developer-id</string>
<key>destination</key><string>upload</string>
<key>signingStyle</key><string>automatic</string>
<key>teamID</key><string>$TEAM_ID</string>
</dict></plist>
EOF
  xcodebuild -exportArchive -archivePath "$archive" -exportPath "$work/upload" \
    -exportOptionsPlist "$work/export.plist" -allowProvisioningUpdates
  tries=0
  until xcodebuild -exportNotarizedApp -archivePath "$archive" -exportPath "$work/notarized" > "$work/log" 2>&1; do
    tries=$((tries + 1))
    if [ "$tries" -ge 60 ]; then cat "$work/log"; exit 1; fi
    sleep 10
  done
  rm -rf "$app"
  cp -R "$work/notarized/RedReel.app" "$app"
  xcrun stapler validate "$app"
  spctl --assess --verbose "$app"
fi
codesign --verify --strict "$app"
ditto -c -k --norsrc --keepParent "$app" "$zip"
shasum -a 256 "$zip"
