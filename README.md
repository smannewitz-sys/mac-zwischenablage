# TenClip

Eine kleine Menüleisten-App für macOS: Sie merkt sich die letzten **10** Dinge, die du kopiert hast (Texte, Bilder, Dateien). Mit **⌥⌘V** öffnest du die Liste, drückst eine Zahl von 1 bis 0, und der Eintrag wird eingefügt. Wichtige Einträge kannst du anpinnen (höchstens 5), sie bleiben, bis du sie löst.

- Alles bleibt lokal auf deinem Mac, keine Cloud, kein Tracking.
- Als Passwort markierte Inhalte werden nicht aufgenommen.

**Status:** Phase 1, Konzeption. Noch kein App-Code.

## Dokumente
- [Konzept](docs/KONZEPT.md)
- [Roadmap](docs/ROADMAP.md)
- [Datenschutz](docs/DATENSCHUTZ.md)
- [Entscheidungen](docs/ENTSCHEIDUNGEN.md)

## Struktur
```
docs/      Konzept, Roadmap, Datenschutz, Entscheidungen
App/       Xcode-Projekt (ab Meilenstein M2)
Tests/     Tests der Verlaufslogik (ab M2)
.github/   Vorlagen für Issues, später CI
```

## Lizenz
[MIT](LICENSE)
