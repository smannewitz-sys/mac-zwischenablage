<p align="center">
  <img src="docs/assets/tenclip-icon.png" alt="TenClip-App-Symbol" width="128" height="128">
</p>

<h1 align="center">TenClip</h1>

<p align="center">
  <b>Deine letzten zehn Kopien. Eine Taste entfernt.</b><br>
  Kleine, kostenlose Menüleisten-App für macOS: <kbd>⌥</kbd><kbd>⌘</kbd><kbd>V</kbd> öffnet die Liste, eine Zahl fügt ein.
</p>

<p align="center">
  <a href="https://github.com/smannewitz-sys/mac-zwischenablage/releases/latest"><img alt="Neueste Version" src="https://img.shields.io/github/v/release/smannewitz-sys/mac-zwischenablage?label=Version&color=0a84ff"></a>
  <img alt="macOS 26 oder neuer" src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white">
  <a href="LICENSE"><img alt="Lizenz: MIT" src="https://img.shields.io/badge/Lizenz-MIT-2ea44f"></a>
  <a href="https://github.com/smannewitz-sys/mac-zwischenablage/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/smannewitz-sys/mac-zwischenablage/total?label=Downloads&color=555"></a>
</p>

<p align="center">
  <a href="https://github.com/smannewitz-sys/mac-zwischenablage/releases/latest"><b>Herunterladen</b></a> ·
  <a href="https://smannewitz-sys.github.io/mac-zwischenablage/">Website</a> ·
  <a href="https://smannewitz-sys.github.io/mac-zwischenablage/en/">English website</a> ·
  <a href="#installation">Installation</a>
</p>

<p align="center">
  <img src="docs/assets/readme/demo.gif" alt="Animation: In einem Textdokument öffnet ⌥⌘V das TenClip-Schnellfenster mit fünf Einträgen, die Taste 5 fügt „Mit freundlichen Grüßen“ ein." width="800">
</p>

TenClip merkt sich die letzten **10** Dinge, die du kopiert hast: Texte, Bilder (z. B. Screenshots) und Dateien. Mehr nicht, und genau das ist der Plan: kein Suchfeld, keine Sammlungen, keine Einstellungsflut.

- **Schnell:** <kbd>⌥</kbd><kbd>⌘</kbd><kbd>V</kbd> öffnet das Schnellfenster am Cursor, <kbd>1</kbd> bis <kbd>0</kbd> fügt direkt ein.
- **Mit Formatierung:** Fettschrift, Links und Tabellen bleiben erhalten. <kbd>⇧</kbd><kbd>↩</kbd> fügt nur den reinen Text ein.
- **Pins:** Wichtige Einträge anpinnen (höchstens 5), sie bleiben, bis du sie löst.
- **Privat:** Alles bleibt lokal auf deinem Mac, keine Cloud, kein Tracking.
- **Passwortschutz:** Passwörter (z. B. aus Apples App „Passwörter“) erscheinen nur maskiert, werden nie gespeichert und nach 60 Sekunden aus TenClip entfernt, ebenso aus der Zwischenablage, falls dort noch unverändert. Details: [Datenschutz](docs/DATENSCHUTZ.md)
- **Kostenlos und Open Source** unter MIT-Lizenz.

<details>
<summary><b>In English</b></summary>

TenClip is a tiny, free menu bar app for macOS that remembers the last **10** things you copied: text, images and files. Press <kbd>⌥</kbd><kbd>⌘</kbd><kbd>V</kbd>, hit a number from 1 to 0, and the item is pasted. Pin up to 5 items to keep them. Everything stays on your Mac, passwords are masked and never stored. The app speaks English and German.

Install with Homebrew: `brew install --cask smannewitz-sys/tap/tenclip`, or download the ZIP from [Releases](https://github.com/smannewitz-sys/mac-zwischenablage/releases/latest). Requires macOS 26 or later. More on the [English website](https://smannewitz-sys.github.io/mac-zwischenablage/en/).
</details>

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

## Mitmachen
Ideen und Fehler gerne als [Issue](https://github.com/smannewitz-sys/mac-zwischenablage/issues) melden. Zum Ausprobieren eines eigenen Builds: [Anleitung zum Testen](docs/TESTEN.md).

## Lizenz
[MIT](LICENSE)
