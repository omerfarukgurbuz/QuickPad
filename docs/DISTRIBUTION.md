# Distribution and release guide

QuickPad has two separate distribution paths: independent Developer ID distribution and Mac App Store distribution. A notarized Developer ID build is not a Mac App Store submission.

## Local and CI builds

`./scripts/build.sh` builds the Universal 2 application at `dist/QuickPad.app` and verifies both arm64 and x86_64 slices. It uses an ad-hoc signature.

[Build QuickPad](https://github.com/omerfarukgurbuz/QuickPad/actions/workflows/build.yml) runs portable persistence tests, native macOS builds and clipboard smoke tests. It uploads `QuickPad-universal` for development; extract both ZIP layers to access the app.

## Signed independent distribution (maintainers)

Use [Sign and notarize QuickPad](https://github.com/omerfarukgurbuz/QuickPad/actions/workflows/notarize.yml) on `main`. The workflow can also run after relevant source changes on main.

Configure these GitHub Actions secrets:

| Secret | Value |
| --- | --- |
| `MACOS_CERTIFICATE` | Base64-encoded password-protected Developer ID Application .p12 including private key |
| `MACOS_CERTIFICATE_PASSWORD` | Password used to export the .p12 |
| `APPLE_ID` | Apple account associated with the developer team |
| `APPLE_TEAM_ID` | Apple Developer Team ID |
| `APPLE_APP_PASSWORD` | App-specific password for notarytool |

Never commit credentials or signing material. The workflow signs with Hardened Runtime, submits to Apple's notary service, staples an accepted ticket, verifies Gatekeeper and uploads the signed ZIP plus SHA-256 checksum.

If Apple is still processing, resume the existing submission with the workflow's `resume_run_id` input and original pending artifact. Do not create unnecessary new submissions.

A completed workflow alone does not guarantee notarization was accepted: verify the final artifact exists and the notarization status is Accepted. The workflow does not automatically create a GitHub Release.

## GitHub release checklist

- Confirm the intended version and build number in [Info.plist](../Info.plist).
- Run tests and complete manual acceptance on the release candidate.
- Verify the notarized artifact corresponds to the intended source revision.
- Download and extract the Actions artifact; retain the inner `QuickPad-notarized-universal.zip` and its `.sha256` file.
- Verify the ZIP checksum with `shasum -a 256 -c QuickPad-notarized-universal.zip.sha256`.
- Create a matching version tag and GitHub Release; attach the signed ZIP and checksum, and write release notes.
- Verify the release download and installation on macOS.

Do not attach the pending artifact, signing material or ad-hoc development build as the production download.

## Mac App Store

The store build, signing, sandbox entitlements, upload, and review are handled separately. Use the [Privacy Policy](../PRIVACY.md), actual app metadata and accurate product screenshots. Record the public App Store URL in the README only after the listing is available.

The repository's Developer ID workflow is not an App Store archive/upload workflow.
