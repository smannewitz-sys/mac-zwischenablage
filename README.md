# TenClip

Eine kleine Menüleisten-App für macOS: Sie merkt sich die letzten **10** Dinge, die du kopiert hast (Texte, Bilder, Dateien). Mit **⌥⌘V** öffnest du die Liste, drückst eine Zahl von 1 bis 0, und der Eintrag wird eingefügt. Wichtige Einträge kannst du anpinnen (höchstens 5), sie bleiben, bis du sie löst.

- Alles bleibt lokal auf deinem Mac, keine Cloud, kein Tracking.
- Als Passwort markierte Inhalte werden nicht aufgenommen.

**Status:** Meilenstein M2: erste Version für Texte. Menüleisten-Liste mit 10 Plätzen, Pins (max. 5), Passwortfilter, Speicherung. Die Tastenkombination ⌥⌘V und direktes Einfügen kommen in M3.

**Ausprobieren:** [Anleitung zum Testen](docs/TESTEN.md)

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
App/Core/              Logik ohne Oberfläche: Verlauf, Pins, Passwortfilter, Speicherung
App/TenClip/           Menüleisten-App (SwiftUI)
App/Resources/         Info.plist
Tests/                 automatische Tests der Logik
scripts/build-app.sh   baut TenClip.app
docs/                  Konzept, Roadmap, Datenschutz, Entscheidungen, Tests
.github/workflows/     automatischer Build und Tests auf einem Mac bei GitHub
```

## Lizenz
[MIT](LICENSE)
