#!/bin/bash
# Baut TenClip.app im Ordner "build".
# Aufruf im Terminal (im Repo-Ordner):  ./scripts/build-app.sh
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release --product TenClip
BIN_DIR="$(swift build -c release --show-bin-path)"

APP="build/TenClip.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN_DIR/TenClip" "$APP/Contents/MacOS/TenClip"
cp App/Resources/Info.plist "$APP/Contents/Info.plist"

# Ad-hoc-Signatur (ohne Apple-Entwicklerkonto). Reicht zum Testen auf dem eigenen Mac.
codesign --force --sign - "$APP"

echo "Fertig: $APP"
