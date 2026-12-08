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

## Tests

- `swift test`: five portable persistence tests.
- macOS CI: Universal 2 compile, architecture and signature checks, isolated clipboard smoke tests on native Apple Silicon and Intel runners.
- Manual macOS acceptance: menu bar toggle, focus, Escape, Unicode persistence after relaunch, copy, clear, undo/redo, resizing, shortcut registration, login toggle, light/dark appearance and Dock visibility.

## License

MIT. See [LICENSE](LICENSE).
