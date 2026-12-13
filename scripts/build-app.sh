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

# App-Symbol (aus dem Iconset erzeugt) und Menüleisten-Symbol
mkdir -p "$APP/Contents/Resources"
iconutil -c icns App/Resources/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
cp App/Resources/MenuBar/MenuBarIconTemplate.png App/Resources/MenuBar/MenuBarIconTemplate@2x.png "$APP/Contents/Resources/"

# Übersetzungen (Deutsch, Englisch)
for LPROJ in App/Resources/*.lproj; do
    cp -R "$LPROJ" "$APP/Contents/Resources/"
done
plutil -lint "$APP"/Contents/Resources/*.lproj/Localizable.strings

# Signatur:
# - Ist SIGN_IDENTITY gesetzt (im automatischen Build: eigenes, gleichbleibendes Zertifikat),
#   wird damit signiert. Dann erkennt macOS neue Versionen als dieselbe App wieder,
#   und die Freigabe „Bedienungshilfen“ bleibt nach Updates erhalten.
# - Sonst Ad-hoc-Signatur (ohne Zertifikat). Reicht zum Testen, aber jede neue Version
#   braucht die Freigabe neu.
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
codesign --force --sign "$SIGN_IDENTITY" ${SIGN_KEYCHAIN:+--keychain "$SIGN_KEYCHAIN"} "$APP"
codesign --display --verbose=2 "$APP" 2>&1 | grep -E "^(Identifier|Authority|Signature)=" || true

echo "Fertig: $APP"
