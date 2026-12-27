# Konzept: TenClip, Mac-Zwischenablage

Stand: 13.12.2026, Version 3 (Antworten von Stephan eingearbeitet) · Phase 1 (Konzeption, noch kein Code)

Eine kleine Menüleisten-App für macOS, die im Hintergrund die letzten 10 Dinge merkt, die du kopiert hast (Texte, Bilder, Dateien). Mit einer Tastenkombination öffnest du die Liste, wählst einen Eintrag und er wird eingefügt. Wichtige Einträge kannst du anpinnen, dann bleiben sie, bis du sie wieder löst.

**Leitprinzip „5 von 5 Sternen“:** Eine Tastenkombination, eine Liste, eine Taste zum Einfügen. Keine Einstellungen nötig, damit es funktioniert. Alles, was man erklären muss, ist zu kompliziert.

---

## 1. Funktionsumfang

### 1.1 Verlauf
- Die App beobachtet die Zwischenablage und legt jeden neuen Inhalt als Eintrag oben in die Liste.
- **Maximal 10 Einträge** (Wert aus deiner Vorgabe).
- **FIFO:** Kommt der 11. dazu, fällt der älteste *nicht angepinnte* Eintrag raus und wird gelöscht. Alle anderen bleiben.
- **Duplikate:** Kopierst du etwas, das schon in der Liste steht, wird es nicht doppelt angelegt, sondern nach oben verschoben.
- Leere Inhalte und reine Leerzeichen werden ignoriert.

### 1.2 Unterstützte Inhalte
| Typ | Version 1 | Anzeige in der Liste |
|---|---|---|
| Text (auch formatierter Text) | ja | erste Zeilen als Vorschau |
| Bilder (z. B. Screenshots) | ja | kleines Vorschaubild |
| Dateien aus dem Finder | ja | Dateiname + Symbol (gespeichert wird der Verweis, nicht eine Kopie der Datei) |
| Links | ja (als Text) | Link-Symbol |

### 1.3 Anpinnen (Pins)
- Jeder Eintrag kann per Klick auf die Stecknadel oder mit **⌘P** in der Liste angepinnt werden.
- Angepinnte Einträge stehen oben, fallen **nie** durch FIFO raus und bleiben auch nach einem Neustart erhalten, bis du sie löst.
- **Pins und Limit (entschieden am 13.12.2026: Variante A):**
  - Es gibt insgesamt **10 Plätze**. Pins belegen Plätze.
  - Pins sind auf **höchstens 5** begrenzt, damit immer mindestens 5 Plätze für den laufenden Verlauf frei bleiben. Versuchst du einen 6. Pin, zeigt die App einen kurzen Hinweis.
  - Begründung: „Maximal 10“ bleibt wörtlich wahr, und der Verlauf kann nie durch Pins blockiert werden.

### 1.4 Löschen
- Einzelnen Eintrag löschen: **⌫** in der Liste.
- „Verlauf leeren“ im Menü (Pins bleiben, außer man bestätigt „Alles löschen“).

### 1.5 Bewusst NICHT in Version 1
Sync zwischen Geräten (iCloud), Suche, Kategorien, Snippets/Textbausteine, mehr als 10 Einträge, Statistiken. Jeder dieser Punkte macht die App komplizierter, ohne das Kernproblem besser zu lösen.

---

## 2. Bedienkonzept

### 2.1 Der Hauptweg (90 % der Nutzung)
1. **Tastenkombination drücken** (festgelegt: ⌥⌘V, vorerst fest eingestellt, siehe ENTSCHEIDUNGEN.md). Ein kleines Fenster erscheint direkt an der Mausposition bzw. am Textcursor.
2. Die Einträge sind nummeriert **1 bis 0**. Zahl drücken = sofort einfügen. Alternativ mit ↑/↓ wählen und **↩** drücken.
3. Das Fenster schließt sich, der Inhalt wird in die App eingefügt, in der du gerade arbeitest.
4. **Esc** schließt ohne Aktion.

Weitere Tasten in der Liste: **⌘P** anpinnen/lösen, **⌫** löschen, **⇧↩** „als reinen Text einfügen“ (ohne Formatierung).

### 2.2 Menüleiste
- Ein schlichtes Symbol in der Menüleiste (kein Dock-Symbol).
- Klick darauf zeigt dieselbe Liste wie die Tastenkombination, plus: Pausieren, Verlauf leeren, Einstellungen, Beenden.
- **Pausieren** (z. B. für 5 Minuten oder bis zum Fortsetzen): In der Zeit wird nichts aufgenommen. Das Symbol zeigt den Pausezustand an.

### 2.3 Einstellungen (bewusst wenige)
- Tastenkombination ändern
- Beim Anmelden automatisch starten (an/aus)
- Apps ausschließen (Liste, vorbelegt mit gängigen Passwortmanagern)
- Direkt einfügen oder nur in die Zwischenablage legen (siehe 2.4)

### 2.4 „Direkt einfügen“ braucht eine Berechtigung
Damit die App den Inhalt nicht nur in die Zwischenablage legt, sondern selbst ⌘V auslöst, muss sie unter *Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen* freigegeben werden. Laut einem Apple-Mitarbeiter (DTS) im Entwicklerforum ist das technisch so geregelt, und der Mac App Store hat einen Zwischenablage-Manager mit genau diesem Vorgehen unter Richtlinie 2.4.5 abgelehnt ([Apple Developer Forums, Thread 820594](https://developer.apple.com/forums/thread/820594)). Das beeinflusst die Frage „App Store oder nicht“ (siehe Abschnitt 6).

Ohne diese Berechtigung funktioniert die App trotzdem: Der gewählte Eintrag liegt dann in der Zwischenablage und du drückst selbst ⌘V.

### 2.5 Erster Start (Onboarding)
Ein einziges Fenster mit drei Punkten: Tastenkombination zeigen, Berechtigung für „Direkt einfügen“ anbieten (Knopf öffnet die richtige Systemeinstellung), „Beim Anmelden starten“ anhaken. Fertig.

---

## 3. Datenschutz und Sicherheit

- **Alles bleibt lokal** auf dem Mac. Keine Cloud, kein Server, keine Analyse-/Tracking-Bibliotheken, keine Netzwerkverbindungen.
- Speicherort: der App-Ordner unter `~/Library/Application Support/TenClip/`. Nur Pins und der aktuelle Verlauf (max. 10) werden gespeichert: Texte (mit Formatierung) und Dateipfade in `history.json`, eine Sicherung nur der Pins in `pins-backup.json`, Bilder als PNG in `images/`. Dateien aus dem Finder werden nicht kopiert, nur ihr Pfad. Fällt ein Eintrag raus oder wird gelöscht, wird seine Bilddatei sofort entfernt.
- **Passwörter (geändert am 13.12.2026 auf Stephans Vorschlag):** Passwörter werden nicht mehr komplett ignoriert, sondern kurz und sicher behandelt:
  - in der Liste nur als `••••••••` sichtbar, mit Schlüssel-Symbol
  - **nie gespeichert** (auch nicht über einen Neustart), **nicht anpinnbar**
  - nach **60 Sekunden** aus TenClip entfernt; steht es dann noch unverändert in der Zwischenablage, wird auch die Zwischenablage geleert
  - „Verlauf leeren“, „Alles löschen“ und das Beenden von TenClip entfernen ein Passwort sofort auch aus der Zwischenablage, falls es dort noch unverändert steht
  - Erkennung über die Markierungen der Konvention [nspasteboard.org](https://nspasteboard.org/): `org.nspasteboard.ConcealedType`, `com.agilebits.onepassword` (1Password)
  - **und** über die App, aus der kopiert wurde: Apples App „Passwörter“ (`com.apple.Passwords`). Grund: Stephans Test am 13.12.2026 zeigte, dass ein daraus kopiertes Passwort ohne Markierung ankam.
- **Gar nicht aufgenommen** werden Inhalte mit diesen Markierungen:
  - `org.nspasteboard.TransientType` (nur kurz in der Zwischenablage)
  - `org.nspasteboard.AutoGeneratedType` (nicht vom Nutzer kopiert)
  - `de.petermaurer.TransientPasteboardType`, `com.typeit4me.clipping`, `Pasteboard generator type` (Textbausteine-Tools)
- **Kopien von iPhone oder iPad** (gemeinsame Zwischenablage, Markierung `com.apple.is-remote-clipboard`) filtert TenClip nicht heraus. Sie werden wie Kopien vom Mac behandelt. Ein Schalter zum Ignorieren ist möglich, aber noch nicht gebaut.
- **Geplant, noch nicht in der App:** Eine Ausschlussliste nach App (z. B. Passwörter-App, Passwortmanager, Banking-Apps). Hinweis: Laut Nutzerberichten markieren nicht alle Passwortmanager jeden Kopiervorgang korrekt, z. B. die Browser-Erweiterung von 1Password ([1Password Community](https://1password.community/discussion/comment/659136)). Darum ist die App-Ausschlussliste wichtig.
- **Neue Datenschutzabfrage von macOS:** Apple hat angekündigt, dass Mac-Apps beim Lesen der Zwischenablage ohne Nutzeraktion eine Systemabfrage auslösen ([MacRumors, 12.05.2025](https://www.macrumors.com/2025/05/12/apple-mac-apps-clipboard-change/); Details zu neuen APIs `detect…` und `accessBehavior`: [Michael Tsai](https://mjtsai.com/blog/2025/05/12/pasteboard-privacy-preview-in-macos-15-4)). Für eine Zwischenablage-App ist das zentral. Wie sich das auf aktuellem macOS konkret verhält, ist in den Quellen nicht abschließend geklärt und wird im ersten Meilenstein auf echter Hardware geprüft. Ein Startfenster, das die Abfrage in einem Satz erklärt, ist geplant, aber noch nicht in der App.

---

## 4. Technik (Empfehlung)

| Bereich | Empfehlung | Grund |
|---|---|---|
| Sprache/UI | **Swift + SwiftUI**, nativ | schnell, klein, sieht aus wie macOS |
| Menüleiste | SwiftUI `MenuBarExtra`, App ohne Dock-Symbol (`LSUIElement`) | offizielle Apple-Lösung, verfügbar ab macOS 13.0 ([Apple-Doku](https://developer.apple.com/documentation/swiftui/menubarextra)) |
| Schnellfenster | `NSPanel` (AppKit), erscheint über anderen Apps ohne sie zu deaktivieren | SwiftUI allein kann das nicht sauber |
| Zwischenablage | `NSPasteboard` mit Abfrage des `changeCount` in kurzem Takt | macOS bietet keine Benachrichtigung bei Änderung |
| Tastenkombination | Bibliothek **KeyboardShortcuts** (sindresorhus), inkl. fertigem Einstellungsfeld | laut Projektseite ab macOS 10.15 und sandbox-/App-Store-kompatibel ([Swift Package Registry](https://swiftpackageregistry.com/sindresorhus/KeyboardShortcuts)) |
| Speicherung | JSON-Datei für die Liste + Bilder als PNG-Dateien daneben | bei max. 10 Einträgen ist keine Datenbank nötig, leicht zu prüfen |
| Autostart | `SMAppService` (Anmeldeobjekt) | Systemweg von Apple |
| Tests | XCTest für die Verlaufslogik (FIFO, Pins, Duplikate, Ausschlüsse) | Logik ist der Kern, muss fehlerfrei sein |
| Build/CI | GitHub Actions auf macOS-Runner: bauen + Tests bei jedem Push | Qualitätssicherung |

**Mindestversion macOS:** Technische Untergrenze ist macOS 13 (wegen `MenuBarExtra`). Stephans Mac hat einen Apple-Chip und aktuelles macOS; das ist unser Entwicklungs- und Testgerät. Weil die App öffentlich werden soll, ist die Mindestversion **macOS 26 Tahoe** (entschieden am 13.12.2026): so laufen auch die neuesten Intel-Macs mit, ohne dass wir viele alte Versionen testen müssen. Zur Einordnung: macOS 27 erschien am 14.09.2026 und läuft nur auf Macs mit M1 oder neuer; macOS 26 Tahoe ist die letzte Version für Intel-Macs ([MacRumors, 10.09.2026](https://www.macrumors.com/2026/09/10/macos-27-golden-gate-release-date/)).

**Abgrenzung zum System:** macOS Tahoe hat einen eingebauten Zwischenablage-Verlauf in Spotlight ([Apple Developer Forums, Thread 794798](https://developer.apple.com/forums/thread/794798)). Unsere App unterscheidet sich durch: feste 10er-Liste, Pins, Zifferntasten-Einfügen, Ausschlussliste. Ich prüfe in M1 kurz, was das System-Feature schon kann, damit wir nichts doppelt bauen.

---

## 5. Repository-Struktur (eigenes Repo, nicht die Homepage)

```
<repo-name>/
├── README.md                 Kurzbeschreibung, Screenshot, Installation
├── LICENSE                   (je nach Entscheidung privat/öffentlich)
├── docs/
│   ├── KONZEPT.md            dieses Dokument
│   ├── ROADMAP.md            Meilensteine
│   └── DATENSCHUTZ.md        was gespeichert wird und was nicht
├── App/                      Xcode-Projekt
│   ├── TenClipApp.swift    Einstieg, MenuBarExtra
│   ├── Clipboard/            Überwachung der Zwischenablage, Filter (Passwörter, Ausschlüsse)
│   ├── History/              Verlaufslogik: FIFO, Pins, Duplikate, Speicherung
│   ├── UI/                   Schnellfenster, Menü, Einstellungen, Onboarding
│   ├── Paste/                Einfügen (Zwischenablage setzen, optional ⌘V auslösen)
│   └── Resources/            Symbole, Lokalisierung (de, en)
├── Tests/
│   └── HistoryTests/         Tests für die Verlaufslogik
└── .github/
    ├── workflows/build.yml   Bauen + Tests
    └── ISSUE_TEMPLATE/       Vorlage für Fehler/Wünsche
```

Arbeitsweise: `main` ist immer lauffähig; jede Änderung kommt über einen Pull Request mit grünen Tests. Jeder Meilenstein wird ein GitHub-Milestone mit Issues.

---

## 6. Verbreitung

| Weg | Vorteil | Nachteil |
|---|---|---|
| **Nur privat** (selbst bauen und nutzen) | am einfachsten, „Direkt einfügen“ möglich | nur für dich |
| **Öffentlich über GitHub** (Download, signiert und notarisiert) | andere können es nutzen, „Direkt einfügen“ möglich | Apple-Entwicklerkonto für Signatur/Notarisierung nötig (Kosten: `[nicht in den Daten]`, bei Apple prüfen) |
| **Mac App Store** | einfache Installation, Bewertungen | „Direkt einfügen“ wurde dort bereits abgelehnt (Abschnitt 2.4), Sandbox-Einschränkungen |

**Entschieden (13.12.2026):** Ziel ist die öffentliche Veröffentlichung über GitHub. Wir entwickeln zunächst privat und veröffentlichen ab M6 als GitHub-Release.

Folgen daraus:
- Für eine Weitergabe ohne Warnmeldungen braucht es Signatur und Notarisierung über ein Apple-Entwicklerkonto (Kosten: `[nicht in den Daten]`, vor M6 bei Apple prüfen). Ohne Konto geht es auch, dann müssen Nutzer die App beim ersten Start manuell freigeben.
- Lizenz: **MIT** (entschieden am 13.12.2026, Datei `LICENSE`).
- README auf Englisch und Deutsch, damit die App international gefunden wird.

---

## 7. Roadmap

| Meilenstein | Inhalt | Ergebnis |
|---|---|---|
| **M0 Konzept** | dieses Dokument, Fragen klären, Repo anlegen | abgestimmtes Konzept |
| **M1 Technik-Check** | Verhalten der macOS-Zwischenablage-Datenschutzabfrage prüfen, System-Verlauf in Spotlight anschauen, Tastenkürzel-Konflikte testen | Risiken geklärt |
| **M2 Kern (nur Text)** | Menüleisten-App, Überwachung, 10er-Liste mit FIFO, Duplikate, Passwortfilter, Tests | nutzbar für Text |
| **M3 Schnellfenster** | Tastenkombination, Zifferntasten, Einfügen, Esc | Hauptweg fertig |
| **M4 Pins + Bilder + Dateien** | Anpinnen mit gewählter Pin-Regel, Bilder/Dateien, Speicherung über Neustart | Funktionsumfang V1 komplett |
| **M5 Feinschliff** | Onboarding, Einstellungen, Ausschlussliste, Pausieren, Autostart, Deutsch/Englisch, Bedienungshilfen (VoiceOver) | „5/5“-Kandidat |
| **M6 Veröffentlichung** | je nach Entscheidung: privat / GitHub-Release / App Store | Version 1.0 |

## 8. Qualitätsziel „5 von 5“
- Funktioniert direkt nach dem ersten Start ohne Einstellungen.
- Schnellfenster erscheint ohne spürbare Verzögerung.
- Kein Datenverlust bei Pins (übersteht Neustart und Absturz).
- Speichert nie ein erkanntes Passwort, und nach 60 Sekunden ist es auch aus TenClip weg.
- Jede Funktion mit Tastatur bedienbar, VoiceOver-tauglich, Hell- und Dunkelmodus.
- Testplan je Meilenstein; wir testen mit dir im Alltag, bevor wir veröffentlichen.

## 9. Offene Fragen an Stephan
1. ~~Pins und Limit~~ → Variante A: 10 Plätze, max. 5 Pins.
2. ~~Tastenkombination~~ → ⌥⌘V bestätigt.
3. ~~macOS-Version~~ → aktuelles macOS, Apple-Chip (M1/M2).
4. ~~App-Name~~ → **TenClip** (Abschnitt 10).
5. ~~Verbreitung~~ → öffentlich über GitHub.
6. ~~Repository~~ → `smannewitz-sys/mac-zwischenablage` angelegt.

## 10. Namensvorschläge

**Entschieden (13.12.2026): TenClip.**
**Stephans Favorit: Clipdeck.** Websuche am 13.12.2026 ergab zwei bestehende Apps mit ähnlichem Namen: „Clip Deck“ (Textbausteine, App Store, auch Mac: [Link](https://apps.apple.com/ie/app/clip-deck/id1621607717)) und „ClipDeck“ (Zwischenablage-Manager für Linux: [Link](https://snapcraft.io/clipdeck)). Für „TenClip“ ergab die Websuche keine gleichnamige App (keine Markenprüfung). Deshalb wurde Clipdeck verworfen.

| # | Name | Idee |
|---|---|---|
| 1 | **Klammer** | Büroklammer = Symbol fürs Kopieren, kurz und deutsch |
| 2 | **TenClip** | sagt sofort, was die App macht: 10 Clips |
| 3 | **Clipdeck** | ein kleines „Kartendeck“ deiner letzten Kopien |
| 4 | **Nadel** | Anspielung auf die Pin-/Stecknadel-Funktion |
| 5 | **Copyloop** | der Kreislauf: Neues rein, Ältestes raus |
| 6 | **Zehn** | minimalistisch, passt zum Prinzip „nur 10“ |
| 7 | **Stash10** | „stash“ = Vorrat zum schnellen Greifen |
| 8 | **Clipstack** | Stapel, oben das Neueste |
| 9 | **Tenfold** | „zehnfach“, klingt wie ein richtiges Produkt |
| 10 | **Ablage** | schlicht deutsch, wie ein Fach auf dem Schreibtisch |

Für eine öffentliche App auf GitHub sind englische oder international lesbare Namen (TenClip, Clipdeck, Clipstack) leichter zu finden.

**Zweite Runde (13.12.2026, Websuche nach exaktem Namen, keine Markenprüfung):**
- Bereits belegt: Clipnest und Copynest (Zwischenablage-Manager, Product Hunt), Recopy (Zwischenablage-App, App Store), Tenfold (Software von LivePerson), Clipstack (mehrere Chrome-Erweiterungen).
- Kein gleichnamiger Treffer gefunden: **TenClip**, **Clipten**, **Pinzette**, **Tenpaste**, **Pinpaste**, **Tenstash**, **Klammer**.
