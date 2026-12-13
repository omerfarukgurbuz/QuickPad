<p align="center">
  <img src="Assets/quickpad-logo.svg" width="112" alt="QuickPad app icon">
</p>
<h1 align="center">QuickPad</h1>
<p align="center"><strong>Capture thoughts instantly.</strong></p>
<p align="center">A lightweight, native macOS menu bar scratchpad.<br>Write, copy, clear — and get back to work.</p>
<p align="center">
  <a href="https://github.com/omerfarukgurbuz/QuickPad/actions/workflows/build.yml"><img src="https://github.com/omerfarukgurbuz/QuickPad/actions/workflows/build.yml/badge.svg?branch=main" alt="Build status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-black" alt="macOS 13 or later">
  <img src="https://img.shields.io/badge/architecture-Universal%202-555555" alt="Apple Silicon and Intel">
</p>
<p align="center">
  <a href="#install">Install</a> ·
  <a href="#features">Features</a> ·
  <a href="#preview">Preview</a> ·
  <a href="CONTRIBUTING.md">Contribute</a> ·
  <a href="PRIVACY.md">Privacy</a>
</p>

QuickPad is a temporary scratchpad with optional heading-based sections, not a note-management system. It lives in your menu bar, opens when you need it, and disappears when you're done. No account, backend, cloud sync, or third-party dependencies.

## Preview

| Capture thoughts instantly | Always one click away |
| :---: | :---: |
| ![QuickPad dark scratchpad with an empty editor](docs/screenshots/01-capture-thoughts.webp) | ![QuickPad with sample plain-text notes](docs/screenshots/02-one-click-away.webp) |
| **Saved locally** | **Fast access, native feel** |
| ![QuickPad with locally saved project notes](docs/screenshots/03-saved-locally.webp) | ![QuickPad with sample meeting notes](docs/screenshots/04-native-macos.webp) |

*Promotional previews based on the app's interface; sample text and desktop composition are illustrative.*

## Features

- **Instant access:** click the menu bar icon or press a global keyboard shortcut.
- **Ready to type:** the editor receives focus when the scratchpad opens.
- **Local autosave:** your text persists after dismissal and relaunch.
- **Heading-based sections:** type `#` followed by a space at the start of a line. Headings are bold, their notes are indented, and dashed rules separate sections. Each heading has independent Copy and Delete actions.
- **Copy All and Clear:** copy the entire scratchpad as plain text or start fresh; clearing and section deletion are undoable.
- **Native experience:** Swift, SwiftUI and AppKit, with light and dark appearances, a resizable panel and no Dock icon.
- **Customizable:** record a global shortcut and configure launch at login.
- **Universal 2:** runs natively on Apple Silicon and Intel Macs without Rosetta.
- **Open source:** MIT-licensed source code, no account or cloud service.

## Install

**Requirements:** macOS 13 (Ventura) or later, on an Apple Silicon or Intel (64-bit) Mac.

### Mac App Store

The initial Mac App Store submission is under review. The store link will be added when the app is available.

### GitHub

Check [Releases](https://github.com/omerfarukgurbuz/QuickPad/releases) for published versions. There is no published GitHub Release yet.

A signed and notarized Universal 2 package is available from [this successful distribution workflow](https://github.com/omerfarukgurbuz/QuickPad/actions/runs/48283620219). Sign in to GitHub and download the **QuickPad-notarized-universal** artifact, extract both ZIP layers, then move `QuickPad.app` to Applications. Actions artifacts expire; if unavailable, use the source installation below.

### Build from source

Install Xcode Command Line Tools if necessary (`xcode-select --install`), then run:

```bash
git clone https://github.com/omerfarukgurbuz/QuickPad.git
cd QuickPad
./scripts/install.sh
```

The installation script builds the Universal 2 app, copies it to Applications and opens it. Quit a running QuickPad instance before installing an update.

A local source build is ad-hoc signed, not Developer ID signed or notarized; macOS may require local approval.

## Usage

| Action | How |
| --- | --- |
| Open scratchpad | Menu bar icon or `Option + Command + N` |
| Dismiss scratchpad | Click the icon again, press Escape, or click outside |
| Create a section | `#` followed by Space at the start of a line, then type a heading |
| Add section notes | Press Enter after a heading and type normally |
| Copy a section | Copy icon beside its heading (plain text) |
| Delete a section | Trash icon beside its heading (undoable) |
| Copy all text | **Copy All** (plain text) |
| Empty the scratchpad | **Clear** (undoable) |
| Undo / redo | Standard macOS editing commands |
| Configure shortcut or login | Settings gear |
| Quit | Settings gear → Quit |

Launch at login is enabled on first launch from Applications where macOS permits it.

## Privacy

QuickPad stores scratchpad text and settings on your Mac. The independently distributed version uses `~/Library/Application Support/QuickPad/scratchpad.txt`; the Mac App Store version uses its sandbox container. No accounts, analytics, advertisements, tracking, or cloud synchronization.

Read the [Privacy Policy](PRIVACY.md) for details.

## Development

```bash
swift test
./scripts/build.sh
```

The build script produces `dist/QuickPad.app` and checks both architectures and the ad-hoc signature. GitHub Actions runs persistence tests and Universal 2 build and clipboard smoke tests on native Apple Silicon and Intel runners.

| Directory | Purpose |
| --- | --- |
| [Sources/QuickPadApp](Sources/QuickPadApp) | Native menu bar UI, editor, shortcut and application lifecycle |
| [Sources/QuickPadCore](Sources/QuickPadCore) | Scratchpad persistence |
| [Tests](Tests) | Core tests |
| [Assets](Assets) | App and menu bar artwork |
| [scripts](scripts) | Build, icon generation and installation |
| [docs](docs) | Distribution and promotional previews |

See [CONTRIBUTING.md](CONTRIBUTING.md) for the development and testing checklist, and [distribution notes](docs/DISTRIBUTION.md) for signing, notarization and release instructions.

## Contributing

Bug reports, focused improvements and documentation contributions are welcome. Open an [issue](https://github.com/omerfarukgurbuz/QuickPad/issues/new/choose) or submit a pull request. Keep changes aligned with QuickPad's lightweight, local-first scratchpad scope.

## License

QuickPad is open source under the [MIT License](LICENSE).

<p align="center">Made for quick thoughts and fewer interruptions.</p>
