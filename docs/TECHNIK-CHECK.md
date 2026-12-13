# M1 Technik-Check (Stand 13.12.2026)

Was sich ohne deinen Mac klären ließ, ist hier mit Quelle festgehalten. Die Punkte, die nur auf echter Hardware prüfbar sind, stehen in [TESTEN.md](TESTEN.md) als Testfälle 2, 8, 10 und 11.

## 1. Bauen ohne Xcode-Projekt

- TenClip ist ein **Swift Package** (`Package.swift`). Ein Skript (`scripts/build-app.sh`) macht daraus `TenClip.app`.
- Vorteil: Es gibt keine schwer lesbare Xcode-Projektdatei, und zum Bauen reichen Apples kostenlose Entwicklerwerkzeuge. In Xcode lässt sich der Ordner trotzdem direkt öffnen.
- **Geprüft im automatischen Build** (GitHub Actions, Runner `macos-26`), Werte aus dem Build-Protokoll vom 13.12.2026:
  - macOS `26.7.3` (Build `25G342`)
  - `Xcode 26.6`
  - `Apple Swift version 6.3.3`
  - Ergebnis: „Executed 17 tests, with 0 failures“, App erfolgreich gebaut.
- Runner-Name `macos-26` laut [GitHub Changelog, 26.02.2026](https://github.blog/changelog/2026-02-26-macos-26-is-now-generally-available-for-github-hosted-runners/).
- Die Mindestversion macOS 26 (`LSMinimumSystemVersion` 26.0) baut damit ohne Probleme.

## 2. Datenschutzabfrage beim Lesen der Zwischenablage

- Apple hat dafür die Eigenschaft `NSPasteboard.accessBehavior` eingeführt, verfügbar ab macOS 15.4, mit den Zuständen `default`, `ask`, `alwaysAllow`, `alwaysDeny` ([Michael Tsai, 12.05.2025](https://mjtsai.com/blog/2025/05/12/pasteboard-privacy-preview-in-macos-15-4/); [ClipboardAI-Blog](https://clipboardai.app/blog/articles/mac-paste-permission-prompt)).
- **Geprüft:** TenClip nutzt diese Eigenschaft und kompiliert damit auf macOS 26 / Xcode 26.6. Steht sie auf `alwaysDeny`, zeigt TenClip einen roten Hinweis in der Liste.
- **Unklar laut Quellen:** ob und wann macOS 26 bzw. 27 die Abfrage für alle Apps wirklich anzeigt. Ein Entwickler berichtet, dass sie bis macOS 26 eine Entwickler-Vorschau war und in den Release Notes von macOS 27.2 ein zugehöriger Schalter entfernt wurde; auf macOS 26.3.1 hat er den Zustand `default` gemessen ([Clipsody PR #15](https://github.com/tillackt/clipsody/pull/15)). Das ist eine Einzelbeobachtung, keine Apple-Doku.
- **Darum Test auf deinem Mac:** TESTEN.md, Fall 2.
- Vorsorge im Code: TenClip liest den Inhalt nur, wenn sich der Änderungszähler (`changeCount`) geändert hat, nicht bei jedem Takt.

## 3. Passwörter

- Filter nach der Konvention von [nspasteboard.org](https://nspasteboard.org/) ist umgesetzt und getestet (Liste in `App/Core/Clipboard/PasteboardFilter.swift`).
- Ob dein Passwortmanager seine Kopien korrekt markiert, ist nur auf deinem Mac prüfbar: TESTEN.md, Fall 8.

## 4. Noch offen (bewusst später)

- Globale Tastenkombination ⌥⌘V: in M3 ohne Zusatzbibliothek über Apples Carbon-Schnittstelle `RegisterEventHotKey` umgesetzt (braucht keine Berechtigung). Die Bibliothek KeyboardShortcuts aus dem Konzept kommt erst dazu, falls die Kombination später änderbar werden soll (vorerst fest, siehe ENTSCHEIDUNGEN.md). Ist ⌥⌘V belegt, zeigt das TenClip-Menü einen Hinweis.
- Direktes Einfügen: simuliertes ⌘V (`CGEvent`), braucht die Freigabe „Bedienungshilfen“ (siehe KONZEPT.md 2.4).
- Zwischenablage-Verlauf in Spotlight: TESTEN.md, Fall 11.
- Signatur/Notarisierung: Version 1.0 (Release v1.0.0, 13.12.2026) ist mit einem eigenen Zertifikat signiert, falls es als Secret hinterlegt ist, sonst „ad hoc“ (`.github/workflows/release.yml`, Schritt „Signatur-Zertifikat laden“), aber nicht von Apple notarisiert. Darum der einmalige Terminal-Befehl bzw. „Dennoch öffnen“ beim ersten Start (TESTEN.md, Weg A). Notarisierung braucht ein Apple-Entwicklerkonto und ist weiter offen.
