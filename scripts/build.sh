#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $(uname -s) != Darwin ]]; then echo 'macOS with Xcode Command Line Tools is required to build QuickPad.app.' >&2; exit 1; fi
app="$PWD/dist/QuickPad.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
xcrun swiftc -sdk "$(xcrun --sdk macosx --show-sdk-path)" -swift-version 5 -O -target arm64-apple-macos13.0 \
  Sources/QuickPadCore/*.swift Sources/QuickPadApp/*.swift \
  -framework AppKit -framework SwiftUI -framework Carbon -framework ServiceManagement \
  -o "$app/Contents/MacOS/QuickPad"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
[[ $(lipo -archs "$app/Contents/MacOS/QuickPad") == arm64 ]]
plutil -lint "$app/Contents/Info.plist"
echo "Built $app"
