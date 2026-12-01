# AltDrag

AltDrag is a small macOS menu bar app that lets you move and resize windows from anywhere inside them, the way "Alt + drag" works on other desktop systems.

- Hold your modifier combination (default: ⌥ Option), then **hold the left mouse button** anywhere in a window and drag to **move** it.
- Hold the same modifier combination, then **hold the right mouse button** and drag to **resize** it. The top-left corner stays fixed.

The modifier combination is configurable from the menu bar icon.

![AltDrag demo: moving and resizing windows](screenshots/demo.gif)

## Requirements

- macOS 13 (Ventura) or later
- Swift 5.9 or later (Xcode 15 or the Command Line Tools)

## Installation

### Download a release

Download the latest `AltDrag-<version>.dmg` from the [Releases page](../../releases), open it and drag `AltDrag.app` onto the Applications shortcut. Eject the disk image, then launch AltDrag from Applications.

A ZIP archive is also available: unzip it and move `AltDrag.app` to your Applications folder. Both formats have a `.sha256` file published next to them to verify the download:

```bash
shasum -a 256 -c AltDrag-<version>.dmg.sha256
```

Then follow the [Grant Accessibility permission](#grant-accessibility-permission) steps below.

### Build from source

```bash
git clone https://github.com/MathieuGery/AltDrag-Macos.git
cd AltDrag
./scripts/package-app.sh
```

The script builds the app in release mode and creates `dist/AltDrag.app` and `dist/AltDrag-<version>.dmg`, using the version in `packaging/Info.plist`. Open the DMG and drag the app onto Applications, or install the bundle directly:

```bash
mv dist/AltDrag.app /Applications/
open /Applications/AltDrag.app
```

### Grant Accessibility permission

AltDrag needs access to the Accessibility API to read and change window positions and sizes.

1. Launch AltDrag. macOS asks for permission, or you can open **System Settings > Privacy & Security > Accessibility** yourself.
2. Enable **AltDrag** in the list. If it is not listed, add `AltDrag.app` with the **+** button.
3. AltDrag silently checks for the permission every 2 seconds, so no restart is needed once it is granted. The system prompt is requested only once per launch, if permission is missing.

The menu bar icon shows **Accessibility permission required** until the permission is granted. The menu also has a shortcut to the Accessibility settings page.

## Usage

Click the AltDrag icon in the menu bar to:

- **Choose the modifier keys**: ⌃ Control, ⌥ Option, ⌘ Command, ⇧ Shift. Check one or more. The combination must be held exactly: keys not in the combination are ignored, and at least one key must stay selected.
- **Enable or disable** AltDrag without quitting it.
- **Open the Accessibility settings**.
- **Quit** AltDrag.

![AltDrag menu bar controls](screenshots/toolbar.png)

| Action | Gesture |
| --- | --- |
| Move a window | Hold the modifier combination, then hold the left mouse button and drag |
| Resize a window | Hold the modifier combination, then hold the right mouse button and drag |

Clicks made with the modifier combination are consumed by AltDrag, so the application under the cursor does not receive them. The window is brought to the front when you start a move or resize.

Resizing has a minimum size of 150 × 100 points.

## Troubleshooting

- **The icon says "Accessibility permission required", even though AltDrag is enabled in System Settings**: quit all running copies of AltDrag and install the app in Applications (do not run it from the DMG). Remove the old AltDrag entry from Privacy & Security > Accessibility, then add `/Applications/AltDrag.app` again and launch that copy. Builds use an ad-hoc signature, so rebuilding or replacing the app can invalidate an earlier permission.
- **Nothing happens when I drag**: make sure AltDrag is enabled in the menu and at least one modifier is selected. Some windows (for example, system dialogs or windows that do not expose their position through Accessibility) cannot be moved or resized.
- **Right-click menus do not appear inside a window while the modifiers are held**: this is expected, because right-click is used for resizing.

## Development

The project is a Swift Package with a single executable target.

```
Package.swift                      Package manifest
Sources/AltDrag/main.swift         Entry point (accessory app, no Dock icon)
Sources/AltDrag/AppDelegate.swift  Menu bar icon and menu
Sources/AltDrag/DragController.swift  Event tap, move and resize logic
Sources/AltDrag/Settings.swift     Preferences stored in UserDefaults
packaging/Info.plist               Bundle metadata used when packaging
scripts/package-app.sh             Builds the app bundle and installation DMG
```

Build and run without packaging:

```bash
swift build
swift run
```

Note that Accessibility permission is granted to the process that runs the binary, so when using `swift run` the permission applies to your terminal. Use the packaged app for regular use.

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## Releasing

Maintainers publish releases from the **Actions** tab: run the **Release** workflow and enter a version such as `1.0.0`. The workflow builds the app and DMG, creates the `v<version>` tag, and attaches the DMG, ZIP and their SHA-256 checksums to a new GitHub release.

## License

AltDrag is released under the [MIT License](LICENSE).
