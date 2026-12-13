# Entscheidungen

| Datum | Thema | Entscheidung |
|---|---|---|
| 13.12.2026 | Tastenkombination | ⌥⌘V, vorerst fest eingestellt (nicht änderbar). Ursprünglich als „in den Einstellungen änderbar“ geplant; Stephan am 13.12.2026: „erstmal fest“ |
| 13.12.2026 | Pins und Limit | Variante A: 10 Plätze insgesamt, höchstens 5 davon angepinnt |
| 13.12.2026 | Verbreitung | öffentlich über GitHub (kein Mac App Store geplant) |
| 13.12.2026 | Testgerät | Mac mit Apple-Chip, aktuelles macOS |
| 13.12.2026 | App-Name | **TenClip** (Clipdeck verworfen wegen bestehender gleichnamiger Apps, siehe KONZEPT.md Abschnitt 10) |
| 13.12.2026 | Mindestversion | macOS 26 Tahoe |
| 13.12.2026 | Lizenz | MIT (Datei LICENSE) |
| 13.12.2026 | Projektform | Swift Package plus Build-Skript statt Xcode-Projektdatei (siehe TECHNIK-CHECK.md, Abschnitt 1) |
| 13.12.2026 | Passwörter | Nicht ignorieren, sondern maskiert anzeigen, nie speichern, nicht anpinnbar, nach 60 s aus TenClip und (falls unverändert) aus der Zwischenablage löschen. Zusätzliche Erkennung: Kopien aus Apples App „Passwörter“ |
