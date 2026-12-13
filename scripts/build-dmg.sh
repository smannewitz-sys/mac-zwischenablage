#!/bin/bash
# Packt build/TenClip.app in ein Installations-Image (build/TenClip.dmg):
# Doppelklick öffnet ein Fenster mit TenClip und einer Verknüpfung zu „Programme“,
# TenClip einfach hinüberziehen.
# Aufruf (nach ./scripts/build-app.sh):  ./scripts/build-dmg.sh
set -euo pipefail
cd "$(dirname "$0")/.."

APP="build/TenClip.app"
STAGING="build/dmg"
DMG="build/TenClip.dmg"

[ -d "$APP" ] || { echo "Erst ./scripts/build-app.sh ausführen."; exit 1; }

rm -rf "$STAGING" "$DMG"
mkdir -p "$STAGING"
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"

hdiutil create -volname "TenClip" -srcfolder "$STAGING" -fs HFS+ -format UDZO -ov "$DMG"

# Image mit derselben Identität signieren wie die App (falls gesetzt)
if [ -n "${SIGN_IDENTITY:-}" ] && [ "$SIGN_IDENTITY" != "-" ]; then
    codesign --force --sign "$SIGN_IDENTITY" ${SIGN_KEYCHAIN:+--keychain "$SIGN_KEYCHAIN"} "$DMG"
fi

rm -rf "$STAGING"
echo "Fertig: $DMG"
