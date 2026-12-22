#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
root=$PWD
version=$(cat VERSION)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
app="$tmp/stage/DockDividerPlus.app"
res="$app/Contents/Resources"
mkdir -p "$app/Contents/MacOS" "$res" "$tmp/Line.iconset" "$tmp/AppIcon.iconset" dist
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" main.swift -o "$tmp/main.$arch"
  clang -Os -target "$arch-apple-macos13.0" Line.c -o "$tmp/helper.$arch"
done
lipo -create "$tmp"/main.* -output "$app/Contents/MacOS/DockDividerPlus"
lipo -create "$tmp"/helper.* -output "$res/Line"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>DockDividerPlus</string>
<key>CFBundleIdentifier</key><string>local.bilical.DockDividers.plus</string>
<key>CFBundleName</key><string>DockDividerPlus</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>CFBundleIconFile</key><string>AppIcon.icns</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
cd "$tmp"
swift "$root/LineIcon.swift"
for n in 16 32 128 256 512; do
  for scale in 1 2; do
    px=$((n*scale))
    suffix=''
    if [[ $scale == 2 ]]; then suffix=@2x; fi
    sips -z "$px" "$px" "$root/AppIcon.png" --out "AppIcon.iconset/icon_${n}x${n}$suffix.png" >/dev/null
  done
done
# Pack the ten PNG representations as an ICNS container.
ruby "$root/icns.rb" Line AppIcon
cp Line.icns AppIcon.icns "$res/"
xattr -cr "$app"
codesign --force --sign - "$res/Line"
codesign --force --sign - "$app"
codesign --verify --strict --deep "$app"
for bin in "$res/Line" "$app/Contents/MacOS/DockDividerPlus"; do
  archs=$(lipo -archs "$bin")
  [[ "$archs" == *arm64* && "$archs" == *x86_64* ]]
done
"$app/Contents/MacOS/DockDividerPlus" --test
ditto -c -k --norsrc --keepParent "$app" DockDividerPlus.zip
ln -s /Applications stage/Applications
hdiutil makehybrid -hfs -hfs-volume-name DockDividerPlus -o raw.dmg stage
hdiutil convert raw.dmg -format UDZO -o DockDividerPlus.dmg
hdiutil verify DockDividerPlus.dmg
shasum -a 256 DockDividerPlus.dmg DockDividerPlus.zip > SHA256SUMS
cp DockDividerPlus.dmg DockDividerPlus.zip SHA256SUMS "$root/dist/"
