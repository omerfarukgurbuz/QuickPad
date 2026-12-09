#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $(uname -s) != Darwin ]]; then echo 'macOS with Xcode Command Line Tools is required to build QuickPad.app.' >&2; exit 1; fi
app="$PWD/dist/QuickPad.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp PrivacyInfo.xcprivacy "$app/Contents/Resources/PrivacyInfo.xcprivacy"
flags=(-D DIRECT_DISTRIBUTION)
if [[ ${APP_STORE_BUILD:-0} == 1 ]]; then flags=(-D APP_STORE); fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sdk=$(xcrun --sdk macosx --show-sdk-path)
for arch in arm64 x86_64; do
  xcrun swiftc -sdk "$sdk" -swift-version 5 -O "${flags[@]}" -target "$arch-apple-macos13.0" \
    Sources/QuickPadCore/*.swift Sources/QuickPadApp/*.swift \
    -framework AppKit -framework SwiftUI -framework Carbon -framework ServiceManagement \
    -o "$tmp/QuickPad-$arch"
done
xcrun lipo -create "$tmp/QuickPad-arm64" "$tmp/QuickPad-x86_64" -output "$app/Contents/MacOS/QuickPad"
xcrun lipo "$app/Contents/MacOS/QuickPad" -verify_arch arm64
xcrun lipo "$app/Contents/MacOS/QuickPad" -verify_arch x86_64
xcrun lipo "$app/Contents/MacOS/QuickPad" -info
# Generate the Finder/application icon from the same vector mark used in the menu bar.
xcrun swiftc -swift-version 5 Sources/QuickPadApp/QuickPadIcon.swift scripts/GenerateIcon.swift -framework AppKit -o "$tmp/generate-icon"
"$tmp/generate-icon" "$tmp/icon.png"
mkdir -p "$tmp/QuickPad.iconset"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$tmp/icon.png" --out "$tmp/QuickPad.iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$tmp/icon.png" --out "$tmp/QuickPad.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$tmp/QuickPad.iconset" -o "$app/Contents/Resources/QuickPad.icns"
if [[ ${APP_STORE_BUILD:-0} == 1 ]]; then
  codesign --force --sign - --entitlements AppStore.entitlements "$app"
else
  codesign --force --sign - "$app"
fi
codesign --verify --strict --all-architectures "$app"
plutil -lint "$app/Contents/Info.plist"
echo "Built Universal 2 application: $app"
