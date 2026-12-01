#!/bin/bash
# Builds AltDrag in release mode and packages it as dist/AltDrag.app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="AltDrag"
APP="$ROOT/dist/$APP_NAME.app"

cd "$ROOT"
swift build -c release

BIN_DIR="$(swift build -c release --show-bin-path)"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
cp "$ROOT/packaging/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/packaging/$APP_NAME.icns" "$APP/Contents/Resources/$APP_NAME.icns"

# Ad-hoc signature: gives the bundle a stable identity for the Accessibility permission.
codesign --force --deep --sign - "$APP"
codesign --verify --verbose "$APP"

echo "Application créée : $APP"
