# TenClip installieren und testen (Stand Version 1.2.1)

Du brauchst **kein Xcode** und musst nichts programmieren. Es gibt drei Wege. Weg A ist der normale.

## Weg A: Veröffentlichte Version laden (empfohlen)

Genau wie in den [Release-Notes zu 1.2.1](release-notes/v1.2.1.md) beschrieben:

1. Öffne die [Download-Seite bei GitHub](https://github.com/smannewitz-sys/mac-zwischenablage/releases/latest) und klicke unten bei **Assets** auf **TenClip.zip**. In Safari liegt danach direkt die App **TenClip** im Ordner **Downloads** (Safari packt sie automatisch aus). Bei anderen Browsern liegt dort eine ZIP-Datei: einmal doppelklicken, dann erscheint TenClip.
2. Ziehe **TenClip** aus **Downloads** in den Ordner **Programme**. Fragt macOS, ob die vorhandene TenClip ersetzt werden soll: **Ersetzen**.
3. **Einmalig im Terminal freigeben.** TenClip ist noch nicht von Apple beglaubigt (notarisiert). Damit macOS die App starten lässt, öffne das Programm **Terminal** (⌘Leertaste, „Terminal“ tippen, ↩) und gib diese Zeile ein, dann ↩:
   ```
   xattr -dr com.apple.quarantine /Applications/TenClip.app
   ```
   Der Befehl entfernt nur bei TenClip die Markierung, die Browser an heruntergeladene Dateien hängen und die Gatekeeper prüft ([Eclectic Light, 11.08.2026](https://eclecticlight.co/2026/08/11/how-can-you-run-code-that-hasnt-been-notarised/)). Bitte **nicht** den Schutz von macOS ganz ausschalten (z. B. „Apps erlauben von: Überall“).
4. TenClip per Doppelklick starten. Oben rechts in der Menüleiste erscheint das TenClip-Symbol.
5. Für direktes Einfügen die Freigabe **Bedienungshilfen** erteilen (siehe Abschnitt „Schnellfenster mit ⌥⌘V“ unten).

**Ohne Terminal geht es auch:** TenClip doppelklicken, in der Meldung **Fertig** wählen (**nicht** „In den Papierkorb legen“), dann  → **Systemeinstellungen** → **Datenschutz & Sicherheit**, ganz nach unten zum Abschnitt **Sicherheit**, beim Satz zu „TenClip“ auf den Knopf klicken, **Dennoch öffnen** wählen und mit Passwort oder Touch ID bestätigen. Der Knopf erscheint nur, **nachdem** du die App einmal zu öffnen versucht hast, und laut Apple nur für etwa eine Stunde. Quelle: [Apple Mac-Benutzerhandbuch, „Open a Mac app from an unknown developer“](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac).

## Weg B: Neuesten Entwicklungsstand testen (für Tests vor dem nächsten Release)

GitHub baut die App bei jeder Änderung automatisch auf einem Mac in der Cloud und prüft sie mit Tests. Dieser Stand kann neuer sein als das letzte Release.

1. Öffne im Browser die Seite **Actions** des Repos: <https://github.com/smannewitz-sys/mac-zwischenablage/actions> (du musst bei GitHub angemeldet sein).
2. Klicke oben in der Liste auf den neuesten Lauf mit grünem Haken ✅ „Build und Tests“.
3. Scrolle auf der Seite nach unten zu **Artifacts** und klicke auf **TenClip-Installer**. Eine ZIP-Datei wird geladen.
4. Öffne den Ordner **Downloads** im Finder. Doppelklicke die ZIP-Datei, dann die darin liegende **TenClip.dmg**. Es öffnet sich ein Fenster mit **TenClip** und **Applications** (= Programme).
5. Ziehe **TenClip** auf **Applications** (**Ersetzen**, falls gefragt). Danach das Fenster schließen und in der Finder-Seitenleiste „TenClip“ auswerfen (⏏).
   (Alternativ gibt es weiterhin das Artefakt **TenClip** mit der App als ZIP.)
6. Einmalig freigeben wie in Weg A, Schritt 3.

## Weg C: Selbst bauen im Terminal (optional)

Nur nötig, wenn Weg A und B nicht klappen. Eine App, die du selbst baust, ist nicht als „aus dem Internet geladen“ markiert, die Freigabe aus Weg A, Schritt 3 entfällt.

1. Öffne das Programm **Terminal** (Spotlight: ⌘Leertaste, „Terminal“ tippen, ↩).
2. Falls noch nie geschehen, installiere Apples Entwicklerwerkzeuge (kostenlos, einmalig): `xcode-select --install` eingeben, ↩ drücken und dem Fenster folgen.
3. Quellcode laden: Öffne <https://github.com/smannewitz-sys/mac-zwischenablage> im Browser, klicke den grünen Knopf **Code** → **Download ZIP**. Im Ordner **Downloads** per Doppelklick entpacken. Es entsteht der Ordner `mac-zwischenablage-main`.
4. Bauen (im Terminal Zeile für Zeile einfügen, jeweils ↩):
   ```
   cd ~/Downloads/mac-zwischenablage-main
   ./scripts/build-app.sh
   open build
   ```
   Der Bau dauert beim ersten Mal ein bis zwei Minuten. Am Ende steht `Fertig: build/TenClip.app`.
5. Im geöffneten Ordner liegt **TenClip**. In **Programme** ziehen und starten.

## Was du ausprobieren solltest (Checkliste)

Nach dem Start erscheint oben rechts in der Menüleiste das TenClip-Symbol. Es gibt kein Dock-Symbol, das ist Absicht.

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
| 10 | Drücke ⌥⌘V in einer App. | Das Schnellfenster erscheint an der Textstelle, sonst an der Maus (siehe unten). Steht im TenClip-Menü „⌥⌘V ist schon belegt“, bitte melden. |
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
| 12 | Klicke in Notizen in ein Textfeld. Drücke ⌥⌘V. | Ein kleines Fenster mit deiner Liste erscheint an der Textstelle, sonst an der Maus. |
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

## Sprache: Deutsch und Englisch

TenClip zeigt alle Texte (Menü, Schnellfenster, Hinweise) in der Sprache deines Macs. Unterstützt sind Deutsch und Englisch. Bei jeder anderen Systemsprache erscheint Englisch.

So testest du Englisch, ohne den ganzen Mac umzustellen:

1. TenClip beenden (Menüleisten-Symbol → „Beenden“).
2. **Systemeinstellungen → Allgemein → Sprache & Region**, unten bei **Apps** auf **+** klicken.
3. **TenClip** auswählen und als Sprache **English** wählen.
4. TenClip wieder starten.
5. Prüfen: Menü (z. B. „Clear History“, „Quit“), Schnellfenster mit ⌥⌘V (Fußzeile „1–0 paste · …“), Hinweise beim Anpinnen.
6. Zurück auf Deutsch: Den Eintrag für TenClip dort wieder entfernen (oder „Deutsch“ wählen) und TenClip neu starten.

Fällt dir ein deutsches Wort in der englischen Ansicht auf (oder umgekehrt), schick mir einfach einen Screenshot.

## Versionsnummer und Tastenkürzel

| # | Was du tust | Was passieren soll |
|---|---|---|
| 27 | Menüleisten-Symbol anklicken und ganz nach unten schauen. | Rechts unten steht klein „TenClip Version …“. Bei Testversionen steht die Build-Nummer in Klammern dahinter, z. B. „1.0.0 (57)“. |
| 28 | Auf die Versionszeile klicken. | Das Fenster „Über TenClip“ öffnet sich mit App-Symbol und Version. |
| 29 | Links unten auf „Tastenkürzel …“ klicken. | Ein Fenster mit den Kürzeln für TenClip, Kopieren/Einfügen und Bildschirmfotos öffnet sich. |
| 30 | ⌃⇧⌘4 drücken und einen Bereich aufziehen. | Das Bildschirmfoto erscheint direkt als Eintrag in TenClip. |
| 31 | Dasselbe mit App-Sprache Englisch (siehe oben). | Alles erscheint auf Englisch („Keyboard Shortcuts“, „About TenClip“). |

## Feinschliff für 1.1

| # | Was du tust | Was passieren soll |
|---|---|---|
| 32 | Pinne einen Eintrag an und öffne das Menü. | Oben steht klein „Angepinnt“ mit den angepinnten Einträgen, darunter eine Linie, dann der übrige Verlauf. Im Schnellfenster (⌥⌘V) genauso. |
| 33 | Kopiere einen Text und schau ins Menü. | Unter dem Eintrag steht „gerade eben“, nach ein paar Minuten „vor 3 Min.“. |
| 34 | Schau dir einen Eintrag an, der älter als 60 Minuten ist. | Statt „vor … Min.“ steht die Uhrzeit, z. B. „14:32“. Von einem früheren Tag zusätzlich Tag und Monat, z. B. „1.12. 14:32“, nie das Jahr. |
| 35 | Kopiere einen langen Text und fahre mit der Maus über den Eintrag (kurz warten). | Ein Tooltip zeigt den längeren Text. Bei Dateien der ganze Pfad. |
| 36 | Schau dir Text-, Bild- und Datei-Einträge an. | Links steht immer ein Symbol in gleicher Größe (Textsymbol, Vorschaubild, Dateisymbol, Schlüssel bei Passwörtern). Alles ist bündig. |
| 37 | Pinne an, löse, lösche einen Eintrag. | Die Liste springt nicht, sondern blendet weich um. |
| 38 | Haken bei „Beim Anmelden starten“ setzen, Mac neu starten. | TenClip läuft nach der Anmeldung von selbst. In Systemeinstellungen → Allgemein → Anmeldeobjekte steht TenClip. |
| 39 | Klick in TextEdit oder Notizen mitten in einen Text, dann ⌥⌘V. | Das Schnellfenster erscheint direkt unter dem Textcursor statt an der Maus. Ganz unten am Bildschirm erscheint es über dem Cursor. |
| 40 | Dasselbe in Safari, Chrome oder der Claude-App. | Klappt es dort nicht, erscheint es wie bisher an der Maus. **Bitte notieren**, in welchen Apps es an der Textstelle erscheint. |

## Neu in 1.2 und 1.2.1

| # | Was du tust | Was passieren soll |
|---|---|---|
| 41 | Kopiere in Safari oder Pages einen Text mit Fettschrift und einem Link. Kopiere danach etwas anderes. In Notizen oder TextEdit: ⌥⌘V, Zahl des ersten Textes. | Fettschrift und Link sind noch da. |
| 42 | Dasselbe, aber den Eintrag mit ↓ wählen und **⇧↩** drücken. | Nur der reine Text wird eingefügt. |
| 43 | Kopiere ein paar Zellen aus Numbers oder Excel, danach etwas anderes. Füge die Zellen mit ⌥⌘V in Pages oder Mail ein. | Es kommt wieder eine Tabelle an. |
| 44 | Kopiere ein Passwort in Apples App „Passwörter“ und wechsle **sofort** mit ⌘Tab in eine andere App. Mehrmals versuchen. | Der Eintrag ist jedes Mal maskiert (`••••••••`). |
| 45 | Kopiere ein Passwort über das Symbol von „Passwörter“ in der Menüleiste (falls eingeschaltet). | **Bitte notieren**, ob es maskiert ist. |
| 46 | Kopiere ein Passwort, klicke dann in TenClip auf „Verlauf leeren“ und drücke in einem Textfeld ⌘V. | Es wird nichts eingefügt. Dasselbe nach „Alles löschen“ und nach „Beenden“. |
| 47 | Versuche, einen 6. Eintrag anzupinnen. | Der Hinweis „Höchstens 5 Pins“ verschwindet nach etwa 5 Sekunden von selbst. |
| 48 | ⌥⌘V in hellem und dunklem Erscheinungsbild öffnen. | Eintrag 1 (oder „Angepinnt“) beginnt direkt oben, ohne leeren Streifen. Runde Ecken und Schatten sehen sauber aus, Klick auf die oberste Zeile, Zahlen, Pfeiltasten und esc funktionieren wie vorher. |
