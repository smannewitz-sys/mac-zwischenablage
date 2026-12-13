# TenClip auf dem eigenen Mac testen (Stand M4: Texte, Bilder, Dateien, Schnellfenster ⌥⌘V)

Du brauchst **kein Xcode** und musst nichts programmieren. Es gibt zwei Wege. Weg A ist der einfachste.

## Weg A: Fertige App von GitHub herunterladen (empfohlen)

GitHub baut die App bei jeder Änderung automatisch auf einem Mac in der Cloud und prüft sie mit Tests.

1. Öffne im Browser die Seite **Actions** des Repos: <https://github.com/smannewitz-sys/mac-zwischenablage/actions> (du musst bei GitHub angemeldet sein).
2. Klicke oben in der Liste auf den neuesten Lauf mit grünem Haken ✅ „Build und Tests“.
3. Scrolle auf der Seite nach unten zu **Artifacts** und klicke auf **TenClip-Installer**. Eine ZIP-Datei wird geladen.
4. Öffne den Ordner **Downloads** im Finder. Doppelklicke die ZIP-Datei, dann die darin liegende **TenClip.dmg**. Es öffnet sich ein Fenster mit **TenClip** und **Applications** (= Programme).
5. Ziehe **TenClip** auf **Applications**. Wenn macOS fragt, ob die vorhandene TenClip ersetzt werden soll: **Ersetzen**. Danach das Fenster schließen und in der Finder-Seitenleiste „TenClip“ auswerfen (⏏).
   (Alternativ gibt es weiterhin das Artefakt **TenClip** mit der App als ZIP.)
6. Doppelklicke TenClip. macOS meldet jetzt, dass die App nicht geöffnet werden kann (sinngemäß: aus dem Internet geladen, Apple konnte sie nicht prüfen). **Das ist erwartet**, weil TenClip noch nicht mit einem Apple-Entwicklerkonto signiert ist (kommt in M6). So erlaubst du sie einmalig:
   1. Klicke in der Meldung auf **Fertig**. Wichtig: **nicht** „In den Papierkorb legen“.
   2. Öffne  (Apfel oben links) → **Systemeinstellungen** → in der linken Spalte **Datenschutz & Sicherheit**.
   3. Scrolle rechts **ganz nach unten** bis zum Abschnitt **Sicherheit**. Dort steht ein Satz zu „TenClip“ mit einem Knopf daneben. Klicke ihn.
   4. In der folgenden Rückfrage wählst du **Dennoch öffnen** (englisch „Open Anyway“).
   5. Gib dein Mac-Passwort ein (oder Touch ID) und bestätige mit **OK**.
   - Siehst du den Knopf nicht: Der Knopf erscheint nur, **nachdem** du die App einmal zu öffnen versucht hast, und laut Apple nur für etwa eine Stunde. Also: TenClip noch einmal doppelklicken, „Fertig“, dann sofort Schritt 2 bis 5.
   - Quelle: [Apple Mac-Benutzerhandbuch, „Open a Mac app from an unknown developer“](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac).
   - Das musst du nur beim ersten Start machen. Danach startet TenClip normal.
7. **Klappt es trotzdem nicht?** Nimm Weg B. Eine App, die du selbst im Terminal baust, ist nicht als „aus dem Internet geladen“ markiert, und die Sperre kommt gar nicht erst. Gatekeeper prüft nämlich die Markierung, die Browser an heruntergeladene Dateien hängen ([Eclectic Light, 11.08.2026](https://eclecticlight.co/2026/08/11/how-can-you-run-code-that-hasnt-been-notarised/); [Apple Community](https://discussions-cn-prz.apple.com/thread/256200611)).
   - Bitte **nicht** den Schutz von macOS ganz ausschalten (z. B. „Apps erlauben von: Überall“). Der Autor der eben genannten Quelle rät ebenfalls davon ab, diese Markierung pauschal zu entfernen.

## Weg B: Selbst bauen im Terminal (optional)

Nur nötig, wenn Weg A nicht klappt.

1. Öffne das Programm **Terminal** (Spotlight: ⌘Leertaste, „Terminal“ tippen, ↩).
2. Falls noch nie geschehen, installiere Apples Entwicklerwerkzeuge (kostenlos, einmalig): `xcode-select --install` eingeben, ↩ drücken und dem Fenster folgen.
3. Quellcode laden: Öffne <https://github.com/smannewitz-sys/mac-zwischenablage> im Browser (angemeldet), klicke den grünen Knopf **Code** → **Download ZIP**. Im Ordner **Downloads** per Doppelklick entpacken. Es entsteht der Ordner `mac-zwischenablage-main`.
4. Bauen (im Terminal Zeile für Zeile einfügen, jeweils ↩):
   ```
   cd ~/Downloads/mac-zwischenablage-main
   ./scripts/build-app.sh
   open build
   ```
   Der Bau dauert beim ersten Mal ein bis zwei Minuten. Am Ende steht `Fertig: build/TenClip.app`.
5. Im geöffneten Ordner liegt **TenClip**. In **Programme** ziehen und starten. Weil die App auf deinem Mac entstanden ist und nicht heruntergeladen wurde, kommt die Sperre aus Weg A hier nicht.

## Was du ausprobieren solltest (Checkliste)

Nach dem Start erscheint oben rechts in der Menüleiste ein kleines Klemmbrett-Symbol. Es gibt kein Dock-Symbol, das ist Absicht.

| # | Test | Erwartung |
|---|---|---|
| 1 | Kopiere in einer beliebigen App einen Text mit ⌘C. Klicke dann auf das TenClip-Symbol. | Der Text steht oben in der Liste mit der Nummer 1. |
| 2 | Erscheint dabei eine Systemabfrage von macOS zur Zwischenablage? | **Bitte notieren:** ja/nein, genauer Wortlaut (am besten Bildschirmfoto mit ⇧⌘4). Dann „Erlauben“ wählen. Das ist der wichtigste Punkt aus dem Technik-Check. |
| 3 | Kopiere 11 verschiedene Texte. | Es stehen nur 10 in der Liste, der älteste ist weg. |
| 4 | Kopiere einen Text, der schon in der Liste steht. | Er wandert nach oben, kein doppelter Eintrag. |
| 5 | Klicke im TenClip-Menü auf eine Zeile. | Mit „Direkt einfügen“ (siehe unten) wird sie in die vorher aktive App eingefügt, sonst liegt sie in der Zwischenablage und du drückst ⌘V. Tipp: Nimm nicht die oberste Zeile, die ist ohnehin das zuletzt Kopierte. |
| 6 | Klicke bei einem Eintrag auf die Stecknadel. | Er steht oben und bleibt, auch wenn du viele neue Texte kopierst. |
| 7 | Versuche, 6 Einträge anzupinnen. | Beim 6. erscheint der Hinweis „Höchstens 5 Pins“. |
| 8 | Kopiere ein Passwort aus der App „Passwörter“ oder deinem Passwortmanager. Öffne TenClip. | Es steht als `••••••••` mit Schlüssel-Symbol oben, ohne Stecknadel. Nach 60 Sekunden ist es aus TenClip verschwunden, und ⌘V fügt nichts mehr ein (sofern du nichts anderes kopiert hast). Nach Beenden und Neustart ist es nicht da. |
| 9 | Beende TenClip („Beenden“ unten rechts) und starte es neu. | Pins und Verlauf sind noch da. |
| 10 | Drücke ⌥⌘V in einer App. | Das Schnellfenster erscheint an der Maus (siehe unten). Steht im TenClip-Menü „⌥⌘V ist schon belegt“, bitte melden. |
| 11 | Öffne Spotlight (⌘Leertaste) und schaue, ob es dort einen Zwischenablage-Verlauf gibt. | **Bitte notieren**, was du siehst. Hilft uns, nichts doppelt zu bauen. |

## Schnellfenster mit ⌥⌘V (ab M3)

**Einmalig: „Direkt einfügen“ erlauben.** Damit TenClip den Text selbst an der Cursorstelle einfügen kann, braucht es die Freigabe „Bedienungshilfen“. Ohne sie funktioniert alles auch, nur musst du nach der Auswahl selbst ⌘V drücken.

1. Beim ersten Einfügen (oder im TenClip-Menü über **Einschalten**) zeigt macOS eine Abfrage. Klicke dort auf den Knopf, der die Systemeinstellungen öffnet.
2. Es öffnet sich **Datenschutz & Sicherheit → Bedienungshilfen**. Schalte den Schalter neben **TenClip** ein und bestätige mit Passwort oder Touch ID.
3. Fertig. Im TenClip-Menü verschwindet der Hinweis „Direkt einfügen ist aus“ (Menü einmal schließen und neu öffnen).

**Falls direktes Einfügen nach einem Update nicht mehr klappt** (oder in der Liste „TenClip-2“ o. ä. auftaucht): Die Freigabe hängt an der Signatur der App. Bei Versionen ohne festes Zertifikat ändert sich die Signatur mit jedem Build, und macOS hält die neue Version für eine andere App ([Beschreibung des Effekts](https://cdn.jsdelivr.net/npm/openclaw@2026.7.1-2/docs/platforms/mac/permissions.md)). Sauber neu anfangen:
1. TenClip beenden (Menü → **Beenden**).
2. **Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen**: jeden TenClip-Eintrag auswählen und mit **–** entfernen.
3. Im Ordner **Programme** nur eine TenClip behalten, Name genau **TenClip** (Kopien wie „TenClip-2“ löschen).
4. TenClip starten, ⌥⌘V, Eintrag wählen, Freigabe neu erteilen.

**Feste Signatur einrichten (einmalig, ca. 5 Minuten).** Danach bleibt die Freigabe bei Updates erhalten:
1. TenClip beenden.
2. Auf <https://github.com/smannewitz-sys/mac-zwischenablage> den grünen Knopf **Code → Download ZIP**, in **Downloads** per Doppelklick entpacken.
3. Terminal öffnen und eingeben (↩ nach jeder Zeile):
   ```
   cd ~/Downloads/mac-zwischenablage-main
   bash scripts/create-signing-cert.sh
   ```
4. Das Skript erstellt ein Zertifikat nur für TenClip, legt nacheinander zwei Werte in die Zwischenablage und öffnet jeweils die GitHub-Seite zum Anlegen eines Secrets. Dort Name eintippen, Wert mit ⌘V einfügen, **Add secret**. Am Ende leert das Skript die Zwischenablage und löscht die Zertifikatsdateien.
5. Danach einmal neu bauen lassen (oder auf die nächste Änderung warten), die neue App laden und die Freigabe ein letztes Mal wie oben neu erteilen.

 Im Build-Protokoll steht dann bei „App bauen“ `Authority=TenClip Self-Signed Code Signing` statt `Signature=adhoc`.

| # | Test | Erwartung |
|---|---|---|
| 12 | Klicke in Notizen in ein Textfeld. Drücke ⌥⌘V. | Ein kleines Fenster mit deiner Liste erscheint an der Maus. |
| 13 | Drücke im Fenster die Taste **3**. | Das Fenster schließt sich, und Eintrag 3 steht an der Cursorstelle. |
| 14 | ⌥⌘V, dann mit ↓ einen Eintrag wählen und ↩ drücken. | Der gewählte Eintrag wird eingefügt. |
| 15 | ⌥⌘V, dann **Esc**. | Das Fenster schließt sich, nichts wird eingefügt. |
| 16 | ⌥⌘V, Eintrag mit ↓ wählen, **⌘P**. | Er wird angepinnt (Stecknadel), das Fenster bleibt offen. |
| 17 | ⌥⌘V, Eintrag mit ↓ wählen, **⌫**. | Er wird gelöscht. |
| 18 | ⌥⌘V, dann irgendwo daneben klicken. | Das Fenster schließt sich. |
| 19 | Probiere 12–13 auch in Safari (Adresszeile), Mail und einer App, die du oft nutzt. | **Bitte notieren**, falls es irgendwo nicht klappt. |

## Bilder, Screenshots und Dateien (ab M4)

**Wichtig bei Screenshots:** Ein normaler Screenshot (⇧⌘4) landet als Datei auf dem Schreibtisch, **nicht** in der Zwischenablage. Damit er in der Zwischenablage (und damit in TenClip) landet, drückst du zusätzlich **ctrl**, also **ctrl ⇧⌘4** bzw. **ctrl ⇧⌘3**. Alternativ: nach dem Screenshot mit ctrl-Klick auf das kleine Vorschaubild unten rechts „In die Zwischenablage sichern“ wählen. Quelle: [Apple Support, „Take a screenshot on Mac“](https://support.apple.com/en-ie/102646).

| # | Test | Erwartung |
|---|---|---|
| 20 | Mache einen Screenshot mit **ctrl ⇧⌘4** (Bereich aufziehen). Öffne TenClip. | Oben steht ein kleines Vorschaubild mit „Bild Breite × Höhe“. |
| 21 | Klicke in Notizen oder Mail in ein Textfeld, ⌥⌘V, Zahl des Bildes. | Der Screenshot wird eingefügt. |
| 22 | Mache denselben Bereich noch einmal als Screenshot. | **Bitte notieren**, ob ein zweiter Eintrag entsteht (gleiches Bild sollte nach oben wandern, ein minimal anderes Bild gibt einen neuen Eintrag). |
| 23 | Markiere im Finder eine Datei und drücke ⌘C. | In TenClip steht der Dateiname mit Symbol. |
| 24 | Gehe in einen anderen Finder-Ordner, ⌥⌘V, Zahl der Datei. | Die Datei wird dorthin kopiert (wie ⌘C/⌘V im Finder). |
| 25 | Kopiere in Safari ein Bild (Rechtsklick → Bild kopieren). | **Bitte notieren**, ob es als Bild oder als Text/Link in TenClip erscheint. |
| 26 | Pinne einen Screenshot an, beende TenClip und starte neu. | Der Screenshot ist noch da. |

TenClip wieder entfernen: App beenden, aus **Programme** in den Papierkorb ziehen, und den Ordner `~/Library/Application Support/TenClip` löschen (Finder → Gehe zu → Gehe zum Ordner …).
