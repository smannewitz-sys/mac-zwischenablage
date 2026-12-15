# TenClip

Eine kleine Menüleisten-App für macOS: Sie merkt sich die letzten **10** Dinge, die du kopiert hast (Texte, Bilder, Dateien). Mit **⌥⌘V** öffnest du die Liste, drückst eine Zahl von 1 bis 0, und der Eintrag wird eingefügt. Wichtige Einträge kannst du anpinnen (höchstens 5), sie bleiben, bis du sie löst.

- Alles bleibt lokal auf deinem Mac, keine Cloud, kein Tracking.
- Passwörter (z. B. aus Apples App „Passwörter“) erscheinen nur maskiert, werden nie gespeichert und nach 60 Sekunden aus TenClip entfernt, ebenso aus der Zwischenablage, falls dort noch unverändert. Details: [Datenschutz](docs/DATENSCHUTZ.md)

**Status:** Version 1.0 ist veröffentlicht ([Release v1.0.0](https://github.com/smannewitz-sys/mac-zwischenablage/releases/tag/v1.0.0)): Texte, Bilder (z. B. Screenshots) und Dateien, ⌥⌘V öffnet das Schnellfenster, eine Zahl fügt direkt ein. 10 Plätze, Pins (max. 5), Passwortschutz, Speicherung. Als Nächstes: Feinschliff (M5).

**Website:** [Deutsch](https://smannewitz-sys.github.io/mac-zwischenablage/) · [English](https://smannewitz-sys.github.io/mac-zwischenablage/en/)

**Ausprobieren:** [Anleitung zum Testen](docs/TESTEN.md)

## Installation

**Mit Homebrew** (am einfachsten, Updates per `brew upgrade`):
```
brew install --cask smannewitz-sys/tap/tenclip
xattr -dr com.apple.quarantine /Applications/TenClip.app
```
Der zweite Befehl ist einmalig nötig, weil TenClip noch nicht von Apple notarisiert ist. Danach weiter bei Schritt 4.

**Von Hand:**

1. Neueste Version laden: [Releases](https://github.com/smannewitz-sys/mac-zwischenablage/releases/latest) → **TenClip.zip** anklicken. Safari legt die App **TenClip** direkt in **Downloads** (bei anderen Browsern die ZIP per Doppelklick entpacken).
2. **TenClip** aus **Downloads** in den Ordner **Programme** ziehen.
3. Einmalig im Terminal (TenClip ist noch nicht von Apple notarisiert):
   ```
   xattr -dr com.apple.quarantine /Applications/TenClip.app
   ```
4. TenClip starten. Für direktes Einfügen unter Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen TenClip einschalten.

Voraussetzung: macOS 26 oder neuer.

## Dokumente
- [Konzept](docs/KONZEPT.md)
- [Roadmap](docs/ROADMAP.md)
- [Datenschutz](docs/DATENSCHUTZ.md)
- [Entscheidungen](docs/ENTSCHEIDUNGEN.md)
- [Technik-Check M1](docs/TECHNIK-CHECK.md)
- [Testen auf dem Mac](docs/TESTEN.md)

## Struktur
```
Package.swift          Bauplan (Swift Package, öffnet sich auch in Xcode)
App/Core/              Logik ohne Oberfläche: Verlauf, Pins, Passwortfilter, Speicherung (Text, Bilder, Dateien)
App/TenClip/           Menüleisten-App (SwiftUI)
App/Resources/         Info.plist
Tests/                 automatische Tests der Logik
scripts/build-app.sh   baut TenClip.app
docs/                  Konzept, Roadmap, Datenschutz, Entscheidungen, Tests
.github/workflows/     automatischer Build und Tests auf einem Mac bei GitHub
```

## Lizenz
[MIT](LICENSE)
