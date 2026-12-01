# Contributing to AltDrag

Thanks for your interest in AltDrag. Bug reports, feature ideas and pull requests are welcome.

## Reporting bugs and requesting features

Open an issue and include:

- Your macOS version and the AltDrag version or commit you are using.
- The modifier combination you selected in the menu.
- What you did, what you expected, and what happened.
- The application whose window misbehaves, if any. Some windows do not expose their position or size through the Accessibility API, and that is useful to know.

## Development setup

1. Install the Xcode Command Line Tools (`xcode-select --install`) or Xcode 15 or later.
2. Clone the repository and build:

   ```bash
   swift build
   ```

3. To test the real app bundle, including Accessibility permission handling, run `./scripts/package-app.sh` and open `dist/AltDrag.app`.

## Pull requests

1. Fork the repository and create a branch from `main`.
2. Keep each pull request focused on one change. Avoid unrelated reformatting.
3. Make sure `swift build -c release` succeeds with no new warnings.
4. Describe what changed and why, and how you tested it. For changes to mouse handling, say which apps and window types you tried.
5. Update the [README](README.md) if you change user-visible behaviour or the build steps.

## Code style

- Follow the Swift API Design Guidelines and the style of the existing code.
- Use 4-space indentation.
- Add comments only where the code needs clarification, such as Accessibility API quirks or event-tap behaviour.
- Menu labels are currently in French. Keep new labels consistent with them, or open an issue to discuss localisation.

## Releases

Releases are published by the **Release** workflow in [.github/workflows/release.yml](.github/workflows/release.yml). Run it from the **Actions** tab with a `X.Y.Z` version. It refuses to run if the release already exists, sets the bundle version in `packaging/Info.plist` for the build, and publishes the DMG, ZIP and their SHA-256 checksums. Keep `packaging/Info.plist` unchanged in pull requests.

## Licensing

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
