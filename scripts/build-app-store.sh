#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${APP_STORE_APP_IDENTITY:?Set APP_STORE_APP_IDENTITY to the Apple Distribution signing identity}"
: "${APP_STORE_INSTALLER_IDENTITY:?Set APP_STORE_INSTALLER_IDENTITY to the Mac Installer Distribution signing identity}"
: "${BUILD_NUMBER:?Set BUILD_NUMBER to a new positive integer for App Store Connect}"
[[ "$BUILD_NUMBER" =~ ^[1-9][0-9]*$ ]] || { echo 'BUILD_NUMBER must be a positive integer.' >&2; exit 1; }
APP_STORE_BUILD=1 ./scripts/build.sh
app="$PWD/dist/QuickPad.app"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$app/Contents/Info.plist"
# Add a profile only when needed for the configured capabilities.
if [[ -n "${APP_STORE_PROFILE:-}" ]]; then
  cp "$APP_STORE_PROFILE" "$app/Contents/embedded.provisionprofile"
fi
# Downloaded provisioning profiles can carry quarantine metadata, which App Store Connect rejects.
xattr -cr "$app"
entitlements=$(mktemp)
trap 'rm -f "$entitlements"' EXIT
cp AppStore.entitlements "$entitlements"
/usr/libexec/PlistBuddy -c "Add :com.apple.application-identifier string MVF69ANCV4.com.quickpad.mac" "$entitlements"
/usr/libexec/PlistBuddy -c "Add :com.apple.developer.team-identifier string MVF69ANCV4" "$entitlements"
codesign --force --timestamp --sign "$APP_STORE_APP_IDENTITY" --entitlements "$entitlements" "$app"
codesign --verify --strict --all-architectures --verbose=2 "$app"
xcrun lipo "$app/Contents/MacOS/QuickPad" -verify_arch arm64
xcrun lipo "$app/Contents/MacOS/QuickPad" -verify_arch x86_64
productbuild --component "$app" /Applications --sign "$APP_STORE_INSTALLER_IDENTITY" "$PWD/dist/QuickPad-AppStore.pkg"
pkgutil --check-signature "$PWD/dist/QuickPad-AppStore.pkg"
echo 'Package created. Validate with an Apple upload tool before submission.'
