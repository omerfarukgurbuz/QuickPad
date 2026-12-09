# QuickPad

A lightweight, native macOS menu bar scratchpad built with Swift and SwiftUI. Designed for macOS 13 (Ventura) or later on Apple Silicon and Intel (64-bit). One Universal 2 app runs natively on both architectures; Rosetta is not required.

QuickPad is a temporary plain-text scratchpad: write, copy, clear and return to work. No accounts, cloud sync, dependencies or backend services.

## Usage

Click the menu bar icon or press Option–Command–N. Click again, press Escape, or click outside to dismiss. Text is saved locally to `~/Library/Application Support/QuickPad/scratchpad.txt`. Copy All copies the entire scratchpad; Clear is undoable. Settings offers shortcut recording, launch at login and quit. Launch at login is enabled on first launch from Applications where macOS permits it.

## Build and install

On an Intel or Apple Silicon Mac with Xcode Command Line Tools:

```sh
./scripts/install.sh
```

Or run `./scripts/build.sh` to build `dist/QuickPad.app`. The script checks both arm64 and x86_64 architectures and the ad-hoc code signature. The app is not Developer ID signed or notarized; macOS may require local approval for first launch.

## GitHub Actions

The native macOS build runs automatically in GitHub Actions. Download the QuickPad-universal artifact after a successful workflow, extract both ZIP layers, then move QuickPad.app to Applications.

## Signed distribution

The regular CI build is ad-hoc signed for development. For public distribution, use the **Sign and notarize QuickPad** workflow on main. Configure these repository Actions secrets first:

| Secret | Value |
| --- | --- |
| MACOS_CERTIFICATE | Base64-encoded password-protected Developer ID Application .p12 (certificate and private key) |
| MACOS_CERTIFICATE_PASSWORD | Password used to export the .p12 |
| APPLE_ID | Apple account associated with the developer team |
| APPLE_TEAM_ID | Apple Developer Team ID |
| APPLE_APP_PASSWORD | App-specific password for notarytool |

Never commit signing credentials. The manual workflow signs with Hardened Runtime, submits to Apple's notary service, staples the accepted ticket, checks Gatekeeper, and uploads QuickPad-notarized-universal plus a SHA-256 checksum. It does not publish a GitHub Release automatically.

## Tests

- `swift test`: five portable persistence tests.
- macOS CI: Universal 2 compile, architecture and signature checks, isolated clipboard smoke tests on native Apple Silicon and Intel runners.
- Manual macOS acceptance: menu bar toggle, focus, Escape, Unicode persistence after relaunch, copy, clear, undo/redo, resizing, shortcut registration, login toggle, light/dark appearance and Dock visibility.

## License

MIT. See [LICENSE](LICENSE).

## Mac App Store preparation

`APP_STORE_BUILD=1 ./scripts/build.sh` produces an ad-hoc signed Universal 2 sandbox development build. It disables first-launch login registration, bundles the privacy manifest, and uses `AppStore.entitlements`. The manually triggered **Check App Store sandbox build** workflow runs this build. Its artifact is for development only and cannot be uploaded to App Store Connect.

An App Store release still requires a verified App ID, an Apple Distribution identity and provisioning profile, an appropriately signed installer or Xcode archive, and validation in App Store Connect. The Developer ID notarization workflow is separate and must not be used as the App Store package. See [Privacy Policy](PRIVACY.md).

To create an App Store installer after the distribution identities are installed, run `BUILD_NUMBER=1 APP_STORE_APP_IDENTITY="Apple Distribution: …" APP_STORE_INSTALLER_IDENTITY="3rd Party Mac Developer Installer: …" ./scripts/build-app-store.sh`. Supply `APP_STORE_PROFILE` only when a provisioning profile is required. Use a new build number for each uploaded build. Validate the installer with an Apple upload tool before submitting it. The script does not upload or notarize it.
