# Contributing to QuickPad

QuickPad is a small, local-first macOS scratchpad. Contributions are welcome, especially bug fixes, accessibility improvements, native macOS compatibility, tests and documentation.

## Before starting

- Search [existing issues](https://github.com/omerfarukgurbuz/QuickPad/issues).
- Open an issue before large changes or new features.
- Keep the app focused: plain text, quick access, no required accounts, cloud services or unnecessary dependencies.

## Development

Use macOS 13 or later with Xcode Command Line Tools (Swift tools version 5.9 or compatible). Fork and clone the repository, create a branch, and run:

```bash
swift test
./scripts/build.sh
open dist/QuickPad.app
```

Quit any running instance first to avoid testing the wrong build. The local build is ad-hoc signed; maintainers' signing credentials are not required.

## Before opening a pull request

- [ ] The change is focused and documented where relevant.
- [ ] `swift test` passes.
- [ ] `./scripts/build.sh` succeeds for changes to the app.
- [ ] Relevant manual behavior has been checked on macOS.
- [ ] No credentials, private notes or personal data are included.
- [ ] UI changes include a screenshot if useful.

### Manual acceptance checklist

Menu bar toggle and global shortcut; automatic focus; Escape and outside-click dismissal; Unicode text persistence after relaunch; Copy All; Clear; undo/redo; resizing; shortcut registration; launch-at-login toggle; light/dark appearance; absence of a Dock icon.

The app supports Apple Silicon and Intel. State which architecture and macOS version you tested. CI verifies both native slices and runs clipboard smoke tests; it does not replace manual UI acceptance.

## Reporting issues

Use the issue templates and provide the app version, macOS version, architecture, steps to reproduce, and expected/actual behavior. Remove private scratchpad text from screenshots and logs.

By contributing, you agree that your contributions may be distributed under the project's [MIT License](LICENSE).
