# TenClip auf dem eigenen Mac testen (Stand M2, nur Text)

Du brauchst **kein Xcode** und musst nichts programmieren. Es gibt zwei Wege. Weg A ist der einfachste.

## Weg A: Fertige App von GitHub herunterladen (empfohlen)

GitHub baut die App bei jeder Änderung automatisch auf einem Mac in der Cloud und prüft sie mit Tests.

1. Öffne im Browser die Seite **Actions** des Repos: <https://github.com/smannewitz-sys/mac-zwischenablage/actions> (du musst bei GitHub angemeldet sein).
2. Klicke oben in der Liste auf den neuesten Lauf mit grünem Haken ✅ „Build und Tests“.
3. Scrolle auf der Seite nach unten zu **Artifacts** und klicke auf **TenClip**. Eine ZIP-Datei wird geladen.
4. Öffne den Ordner **Downloads** im Finder. Doppelklicke die ZIP-Datei(en), bis ein Symbol **TenClip** (die App) erscheint. Es kann sein, dass du zweimal entpacken musst (ZIP in ZIP).
5. Ziehe **TenClip** in den Ordner **Programme**.
6. Doppelklicke TenClip. Weil die App noch nicht mit einem Apple-Entwicklerkonto signiert ist, meldet macOS beim ersten Start, dass sie nicht geöffnet werden kann. Das ist erwartet. So erlaubst du sie einmalig:
   - Klicke in der Meldung auf **Fertig** (nicht „In den Papierkorb“).
   - Öffne  → **Systemeinstellungen** → **Datenschutz & Sicherheit**.
   - Scrolle nach unten zum Bereich **Sicherheit**. Dort steht ein Hinweis zu TenClip mit dem Knopf **Dennoch öffnen** (englisch „Open Anyway“). Klicke ihn und bestätige mit deinem Mac-Passwort.
   - Quelle für diesen Ablauf: [Apple Mac-Benutzerhandbuch, „Open a Mac app from an unknown developer“](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac). Laut Apple ist der Knopf etwa eine Stunde nach dem Öffnungsversuch verfügbar.

## Weg B: Selbst bauen im Terminal (optional)

Nur nötig, wenn Weg A nicht klappt.

1. Öffne das Programm **Terminal** (Spotlight: ⌘Leertaste, „Terminal“ tippen, ↩).
2. Falls noch nie geschehen, installiere Apples Entwicklerwerkzeuge (kostenlos, einmalig): `xcode-select --install` eingeben, ↩ drücken und dem Fenster folgen.
3. Repo laden und bauen (Zeile für Zeile einfügen, jeweils ↩):
   ```
   git clone https://github.com/smannewitz-sys/mac-zwischenablage.git
   cd mac-zwischenablage
   git checkout claude/project-thread-d1rm4o
   ./scripts/build-app.sh
   open build
   ```
4. Im geöffneten Ordner liegt **TenClip**. In **Programme** ziehen und starten.

## Was du ausprobieren solltest (Checkliste)

Nach dem Start erscheint oben rechts in der Menüleiste ein kleines Klemmbrett-Symbol. Es gibt kein Dock-Symbol, das ist Absicht.

| # | Test | Erwartung |
|---|---|---|
| 1 | Kopiere in einer beliebigen App einen Text mit ⌘C. Klicke dann auf das TenClip-Symbol. | Der Text steht oben in der Liste mit der Nummer 1. |
| 2 | Erscheint dabei eine Systemabfrage von macOS zur Zwischenablage? | **Bitte notieren:** ja/nein, genauer Wortlaut (am besten Bildschirmfoto mit ⇧⌘4). Dann „Erlauben“ wählen. Das ist der wichtigste Punkt aus dem Technik-Check. |
| 3 | Kopiere 11 verschiedene Texte. | Es stehen nur 10 in der Liste, der älteste ist weg. |
| 4 | Kopiere einen Text, der schon in der Liste steht. | Er wandert nach oben, kein doppelter Eintrag. |
| 5 | Klicke auf eine Zeile (oder drücke bei offener Liste die Zahl 1–0). Wechsle in ein Textfeld und drücke ⌘V. | Der gewählte Text wird eingefügt. |
| 6 | Klicke bei einem Eintrag auf die Stecknadel. | Er steht oben und bleibt, auch wenn du viele neue Texte kopierst. |
| 7 | Versuche, 6 Einträge anzupinnen. | Beim 6. erscheint der Hinweis „Höchstens 5 Pins“. |
| 8 | Kopiere ein Passwort aus der Passwörter-App oder deinem Passwortmanager. | **Bitte notieren**, ob es in der Liste erscheint (es sollte nicht). |
| 9 | Beende TenClip („Beenden“ unten rechts) und starte es neu. | Pins und Verlauf sind noch da. |
| 10 | Drücke ⌥⌘V in einer App. | In M2 passiert noch nichts (kommt in M3). **Bitte notieren**, ob ⌥⌘V in deinen Apps schon etwas anderes tut. |
| 11 | Öffne Spotlight (⌘Leertaste) und schaue, ob es dort einen Zwischenablage-Verlauf gibt. | **Bitte notieren**, was du siehst. Hilft uns, nichts doppelt zu bauen. |

TenClip wieder entfernen: App beenden, aus **Programme** in den Papierkorb ziehen, und den Ordner `~/Library/Application Support/TenClip` löschen (Finder → Gehe zu → Gehe zum Ordner …).
