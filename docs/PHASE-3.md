# Erry – Plan für Phase 3: Sammeln und Drive

**Stand:** 07.12.2026
**Status:** Freigegeben am 07.12.2026
**Grundlage:** [KONZEPT.md](KONZEPT.md) (Abschnitte 4 „Eingang“, 5, 6, 10 und 11), [STIL.md](STIL.md)

## Ziel

Alles, was du unterwegs oder beim Recherchieren findest, kommt schnell in Erry und von dort aufs Board oder in einen Text: Fotos, Screenshots, Links, Dateien jedes Formats und Dateien aus deinem Google Drive. Am Ende sammelst du eine Woche lang für ein Uni-Projekt über den Eingang und ziehst es in deine Seiten.

**Drin:**
- **Eingang:** eine Ablage für Gesammeltes, das noch keinem Projekt gehört
- **Link-Karten** mit Titel, Beschreibung und Vorschaubild
- **Datei-Karten** für jedes Format (DWG, SketchUp, Excel …) mit Vorschau, Doppelklick öffnet im Standardprogramm
- **Bilder, Links und Dateien in Text-Seiten**
- **Drive-Browser:** Dateien aus deinem Drive importieren oder verknüpfen
- **iPhone:** Eingang, Kamera, Teilen-Menü (zusammen mit Phase 2, Schritt 9)

**Bewusst noch nicht drin:** Ebenen, benannte Stile, Rahmen und PDF-Export, Hilfslinien, Verbinder, Freihand (Phase 4); Widgets und Versionsverlauf (Phase 5). Keine eigene Sammlung pro Projekt (KONZEPT.md, 14): der Eingang ist der einzige Sammelort.

**Reihenfolge wie besprochen:** erst alles am Desktop, das iPhone am Schluss zusammen mit dem offenen Schritt 9 aus Phase 2.

## So sieht es aus

**Eingang** (in der Seitenleiste unter Heute, mit Zahl):

```
┌──────────────┬──────────────────────────────────────────────────┐
│ ☀ Heute      │  Eingang                                    12   │
│ ⤓ Eingang 12 │                                                  │
│ ⌕ Suchen     │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐     │
│              │  │  Foto  │ │ Link   │ │  DWG   │ │  Foto  │     │
│ Uni          │  │        │ │ Titel  │ │ ▭▭▭▭   │ │        │     │
│  Entwerfen 3 │  └────────┘ └────────┘ └────────┘ └────────┘     │
│  Licht       │  Lobby      archdaily   Grundriss  Screenshot    │
│              │  „Farbe?“                                         │
│              │                                                  │
│              │  Hineinziehen, ⌘V oder + fügt hinzu.             │
└──────────────┴──────────────────────────────────────────────────┘
```

Von dort ziehst du Karten auf ein Board in der Seitenleiste oder in eine offene Seite (Board oder Text). Dazu öffnet sich der Eingang als schmale Spalte neben der Seite, wie das Aufgaben-Panel.

**Link-Karte und Datei-Karte auf dem Board:**

```
┌──────────────────────┐   ┌──────────────────────┐
│ ▓▓▓▓ Vorschaubild ▓▓ │   │      ▭▭▭▭▭▭▭▭        │
│ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓ │   │   (Quick-Look-Bild)  │
├──────────────────────┤   ├──────────────────────┤
│ Hotel Lobby, Wien    │   │ DWG  Grundriss_EG    │
│ archdaily.com        │   │      2,4 MB · Drive ↗ │
└──────────────────────┘   └──────────────────────┘
 Klick: Link öffnen          Doppelklick: im Programm öffnen
```

**Drive-Browser** (Dialog aus Glas):

```
┌─ Aus Google Drive ───────────────────────── ⌕ Suchen ─┐
│ Meine Ablage › Uni › Entwerfen 3                       │
│  ▸ Abgabe                                              │
│  ▭ Grundriss_EG.dwg        2,4 MB   gestern            │
│  ▭ Modell.skp             38 MB    3. Dez.             │
│  ▣ Referenz.jpg            1,1 MB   1. Dez.             │
│                                                        │
│                    [ Importieren ]  [ Verknüpfen ]      │
└────────────────────────────────────────────────────────┘
```

## Ablauf

```
1 Datei-Karten: jedes Format aufs Board
2 Link-Karten: Links mit Vorschau
3 Eingang am Desktop
4 Bilder, Links und Dateien in Text-Seiten
5 Drive-Browser: importieren und verknüpfen
6 Suche und Feinschliff
7 iPhone: Boards (Phase 2, Schritt 9), Eingang, Kamera, Teilen-Menü
8 Windows prüfen, Alltagstest
```

### Schritt 1: Datei-Karten

- Neue Elementart **Datei**: jede Datei, die kein Bild und kein PDF ist, wird zur Karte (Hineinziehen, ⌘V, Dialog wie bei Bildern). Datei nach Inhalt wie bisher, im Sync über dein Drive.
- Karte zeigt Vorschau, Formatkürzel, Namen und Größe. **Mac:** Vorschau über Quick Look (kleines Swift-Modul, KONZEPT.md, 3). **Windows:** zunächst ein Symbol nach Format; eine echte Vorschau über Windows selbst folgt, wenn es im Alltag fehlt. Vorschaubilder erzeugt jedes Gerät selbst (nicht im Sync).
- **Doppelklick öffnet im Standardprogramm:** Erry legt dafür eine Kopie mit dem echten Dateinamen in einen eigenen Ordner und öffnet sie. Änderungen daran sieht Erry nicht automatisch; dafür ist das Verknüpfen (Schritt 5) da.
- Einstellungen im Panel wie bei Bildern (Rahmen, Ecken, Schatten, Deckkraft).

**Fertig, wenn:** eine DWG, eine Excel-Datei und eine ZIP auf dem Board liegen, eine Vorschau zeigen und sich per Doppelklick öffnen lassen.

### Schritt 2: Link-Karten

- Neue Elementart **Link**: Ein kopierter Link wird bei ⌘V auf dem Board zur Link-Karte (auch Hineinziehen aus dem Browser).
- Titel, Beschreibung und Vorschaubild holt Erry selbst von der Seite (Open-Graph-Angaben), ohne fremden Dienst. Das Vorschaubild wird als Datei abgelegt und synchronisiert, damit die anderen Geräte die Seite nicht erneut laden müssen.
- Offline oder ohne Angaben: Karte mit Adresse und Seitensymbol, später nachgeladen.
- Klick auf die Karte (bei gedrückter ⌘-Taste oder über das Kontextmenü) öffnet den Link im Browser; normaler Klick wählt aus wie bei jedem Element.

**Fertig, wenn:** Links von ArchDaily, Pinterest, YouTube und einer Seite ohne Vorschaubild sinnvoll aussehen.

### Schritt 3: Eingang am Desktop

- **Eingang** in der Seitenleiste unter Heute, mit der Zahl der Einträge. Neue Tabelle (Schema 8, geprüfte Migration), im Sync.
- Ein Eintrag ist eine Datei (Foto, PDF, jedes Format) oder ein Link, mit kurzer Notiz.
- Hinzufügen: Hineinziehen auf den Eingang (auch auf den Eintrag in der Seitenleiste), ⌘V in der Eingangs-Ansicht, Knopf +.
- Einsortieren: Karten aus dem Eingang aufs Board oder in eine Text-Seite ziehen. In einer offenen Seite blendet ein Knopf in der Topbar den Eingang als schmale Spalte ein.
- Nach dem Einsortieren verschwindet der Eintrag aus dem Eingang (die Datei lebt in der Seite weiter, nichts wird gelöscht), rückgängig mit ⌘Z.

**Fertig, wenn:** du zehn Dinge gesammelt und in zwei Seiten einsortiert hast, ohne dass etwas verloren geht.

### Schritt 4: Bilder, Links und Dateien in Text-Seiten

- Neue Blockarten im Text-Format: **Bild**, **Link-Karte**, **Datei** (KONZEPT.md, 5). Das Text-Format bleibt editorunabhängig; alte Seiten bleiben gültig.
- Einfügen per ⌘V, Hineinziehen (auch aus dem Eingang) und über „/“-Menü bzw. Kontextmenü.
- Bilder in voller Lesebreite oder kleiner, Link- und Datei-Karten wie auf dem Board, nur flach.
- Die Sicherung als Markdown bekommt Bilder und Links als normale Markdown-Verweise.

**Fertig, wenn:** eine Vorlesungsnotiz mit drei Fotos, einem Link und einer PDF als Datei-Karte geschrieben, synchronisiert und auf dem zweiten Gerät gleich angezeigt wird.

### Schritt 5: Drive-Browser

- Dialog „Aus Google Drive“: Ordner durchblättern, suchen, zuletzt geänderte Dateien zuerst; Vorschaubilder von Google.
- **Importieren:** Erry legt eine Kopie an (wie Hineinziehen). Für Bilder, PDFs und alles, was sich nicht mehr ändert.
- **Verknüpfen:** Die Datei bleibt im Drive. Erry merkt sich die Drive-Datei und zeigt immer die aktuelle Version: Beim Öffnen des Boards und alle paar Minuten prüft Erry, ob sie sich geändert hat, und holt sie neu. Für Arbeitsdateien (DWG, SketchUp, Excel).
- Verknüpfte Karten tragen ein kleines Drive-Zeichen. Doppelklick: Ist „Google Drive für Desktop“ installiert, öffnet Erry die echte Datei dort (Änderungen landen direkt im Drive), sonst in Google Drive im Browser. Nie eine heruntergeladene Kopie, sonst kämen Änderungen nicht im Drive an.
- Ohne Google-Anmeldung ist der Knopf ausgegraut mit Hinweis.

**Fertig, wenn:** eine verknüpfte Datei, die du im Drive änderst, nach spätestens fünf Minuten in Erry aktuell ist.

### Schritt 6: Suche und Feinschliff

- Suche findet Einträge im Eingang (Notiz, Dateiname, Link-Titel) sowie Link-Titel und Dateinamen auf Boards und in Texten.
- Kontextmenüs, Tastenkürzel und Hinweise für die neuen Karten.
- Gemessen: Stress-Board mit 200 Link- und Datei-Karten zusätzlich bleibt flüssig.

### Schritt 7: iPhone

- Zuerst der offene Schritt 9 aus Phase 2: Boards ansehen, verschieben, zoomen, Foto hinzufügen, langes Drücken fürs Menü.
- **Eingang** als eigener Tab in der Tab-Leiste (Heute, Projekte, Eingang, Suche; STIL.md, 12 sieht ihn schon vor).
- **Kamera:** Foto direkt in den Eingang.
- **Teilen-Menü:** Aus Safari, Fotos, Dateien und anderen Apps „Erry“ wählen, mit optionaler Notiz; landet im Eingang. Dafür braucht es eine Share Extension (kleines Swift-Modul) und eine gemeinsame Ablage zwischen Extension und App (App Group).

**Fertig, wenn:** du unterwegs ein Foto und einen Link geteilt hast und beides am Mac im Eingang liegt.

### Schritt 8: Windows und Abschluss

- Windows-Build, alle Schritte dort durchgehen, Stresstest auf dem PC.
- Alltagstest: eine Woche mit dem Eingang sammeln.

**Fertig, wenn:** du eine Woche lang über den Eingang gesammelt und alles einsortiert hast, ohne dass etwas verloren ging, auf Mac und Windows.

## Was du in Phase 3 tun musst

- Für das Teilen-Menü am echten iPhone: vermutlich das Apple Developer Program (99 $ pro Jahr). Ohne läuft Erry nur 7 Tage am Stück, und ob die gemeinsame Ablage für das Teilen-Menü ohne bezahltes Konto geht, prüfe ich vor Schritt 7
- Für Windows: den PC, oder die Entscheidung, Windows automatisch über GitHub bauen zu lassen (KONZEPT.md, 13)
- Echte Links, Dateien und Drive-Ordner zum Ausprobieren

## Entschieden (07.12.2026)

1. **Einsortieren:** Ein Eintrag verschwindet aus dem Eingang, sobald er auf einem Board oder in einem Text liegt. Nichts wird gelöscht, ⌘Z holt ihn zurück.
2. **Verknüpfte Drive-Dateien öffnen:** über „Google Drive für Desktop“, wenn installiert, sonst im Browser.

## Ergebnisse

| Schritt | Ergebnis | Datum |
|---|---|---|
| 1 Datei-Karten | Neue Elementart „datei“: jede Datei, die kein Bild und kein PDF ist (Drag & Drop, ⌘V, Auswahl-Dialog ohne Typfilter), wird zur Karte mit Format, Name und Größe. Mac: Quick-Look-Vorschau über den Kanal „erry/bilder“ (Methode „vorschau“), aufgehoben in `<App-Ordner>/vorschauen`; Formate ohne Vorschau (z. B. DWG ohne Programm) zeigen das Kürzel. Doppelklick oder Kontextmenü „Öffnen“ öffnet eine schreibgeschützte Kopie im Standardprogramm (`<App-Ordner>/geoeffnet`). Tests: Format/Größe, Dateiname, Karte mit Panel und Menü. Offen: Drag & Drop und Öffnen nur im Test und mit Swift-Probe geprüft, nicht in der laufenden App durchgeklickt; Windows ohne Vorschau, ungeprüft | 07.12.2026 |
| 2 Link-Karten | Neue Elementart „link“: ⌘V mit einem kopierten Link (außer Errys eigener Kopie) und Hineinziehen aus dem Browser legen eine Link-Karte an. Titel, Beschreibung und Vorschaubild holt Erry selbst (Open Graph, ganze Seite durchsucht; YouTube über die eigene oEmbed-Schnittstelle von YouTube wegen der EU-Einwilligungsseite). Das Bild wird als Datei abgelegt und synchronisiert. Offline: Karte mit Adresse, beim nächsten Öffnen des Boards erneut versucht. Öffnen per ⌘-Klick, Doppelklick oder „Link öffnen“. Geprüft gegen ArchDaily, YouTube, Pinterest und example.com (ohne Bild). Offen: Hineinziehen aus Safari/Chrome nicht in der laufenden App durchgeklickt; Suche findet bisher nur die Adresse (Titel folgt in Schritt 6) | 07.12.2026 |
| 3 Eingang | Neue Tabelle `eingaenge` (Schema 8, geprüfte Migration), im Sync als Tabelle `eingang`; Dateien des Eingangs werden vorab geholt. Seitenleiste: „Eingang“ unter Heute mit Zahl, nimmt Hineingezogenes direkt auf. Ansicht mit Karten (Vorschau, Name, Adresse/Größe, Notiz), Hinzufügen per Hineinziehen, ⌘V, +; Rechtsklick: Öffnen, Notiz, Papierkorb (dort wiederherstellbar). Topbar-Knopf blendet den Eingang als Spalte links neben der Seite ein; Karten aufs Board ziehen legt sie dort ab, wo losgelassen wird, und markiert den Eintrag im selben Schritt als einsortiert (⌘Z holt beides zurück). Links im Eingang bekommen Titel und Bild wie auf dem Board. Test: Ansicht, Spalte, Ziehen, ⌘Z. Offen: Ziehen in Text-Seiten folgt mit Schritt 4; Ziehen auf ein Projekt in der Seitenleiste nicht gebaut; im Alltag noch nicht ausprobiert | 07.12.2026 |
| 4 Text-Seiten | Neue Blockarten „bild“, „link“ und „datei“ im eigenen Textformat (Feld `datei` und `angaben`); `text` trägt Namen bzw. Adresse, damit ältere Apps sie als Absatz zeigen. Im Editor ein eigener Baustein: Bilder in voller Lesebreite oder halb so breit (Kontextmenü „Kleiner“/„Volle Breite“), Link- und Datei-Karten flach, 64 hoch, mit Vorschau. Einfügen: ⌘V (kopierte Dateien und Bilder; ein Link allein in leerer Zeile wird Link-Karte; sonst Text, auch wenn Word/Pages ein Bild beilegen), Hineinziehen aus Finder/Browser an die Stelle unter dem Zeiger, aus der Eingangs-Spalte (einsortiert, ⌘Z holt den Eintrag zurück), Kontextmenü „Bild oder Datei einfügen …“. PDFs werden Datei-Karten. Doppelklick oder „Öffnen“ öffnet; „Entfernen“ im Menü. Link-Titel und -Bild holt Erry nach. Dateien in Text-Seiten werden vorab geholt; Markdown-Sicherung mit `![Name](Datei)` bzw. `[Titel](Adresse)`. Tests: Format, Markdown, benutzte Dateien, Anzeige, ⌘V, Kleiner, Eingang mit ⌘Z. Offen: Ziehen aus Finder/Browser und das Fertig-Kriterium (zweites Gerät) nicht in der laufenden App durchgeklickt; das „/“-Menü entfällt zugunsten des Kontextmenüs; Nachladen des Link-Titels ist ein eigener ⌘Z-Schritt | 07.12.2026 |
| 5 Drive-Browser | Dialog „Aus Google Drive“ (Wolken-Knopf in der Board-Palette, im Eingang und im Kontextmenü von Text-Seiten): „Zuletzt“, „Meine Ablage“ mit Pfad, Suche beim Tippen, Vorschaubilder von Google, Mehrfachauswahl mit ⌘. **Importieren** legt eine Kopie an wie Hineinziehen (Google-Dokumente als PDF). **Verknüpfen** (nur auf Boards) legt eine Datei-Karte mit „Drive ↗“ an; Erry merkt sich Datei, Stand (Version) und Pfad und prüft beim Öffnen des Boards und alle 3 Minuten, ob es einen neuen Stand gibt, und holt ihn (nicht rückgängig zu machen, kein Schritt des Nutzers). Doppelklick öffnet die echte Datei über Google Drive für Desktop (Mac: `~/Library/CloudStorage/GoogleDrive-…/Meine Ablage`, dafür eine Lese-Ausnahme in den Entitlements; Windows: Laufwerk mit „Meine Ablage“), sonst Google Drive im Browser. Ohne Anmeldung ist der Knopf ausgegraut (Knöpfe ohne Funktion jetzt allgemein in `text-3`, STIL.md 8). Tests: Drive-Browser gegen nachgestelltes Drive (Ordner, Suche, Stand, 404, Pfad, Inhalt, Export), Dialog bis „Verknüpfen“, Drive-Zeichen. Offen: nicht gegen dein echtes Drive durchgeklickt; Fertig-Kriterium (Änderung im Drive nach höchstens 5 Minuten in Erry) ungeprüft; freigegebene Ablagen nicht im Browser | 07.12.2026 |
| 6 Suche, Feinschliff | **Suche** (Schema 9, geprüfte Migration, Index neu aufgebaut): offene Einträge im Eingang mit Link-Titel bzw. Dateiname, Notiz und Adresse (eigene Trefferart „Eingang“ in ⌘K, öffnet den Eingang; Einsortiertes wird dort gefunden, wo es liegt); Link-Titel von Link-Karten zählen zum Board, Link-Titel und Dateinamen in Text-Seiten zum Text. **Feinschliff:** ⌘O öffnet die gewählte Karte (Datei, Link, PDF, Bild), PDFs auch per Doppelklick; Kontextmenü mit „Link kopieren“, bei verknüpften Karten „Im Drive öffnen“ und „Verknüpfung lösen“ (rückgängig zu machen); Hinweis im Eingang nennt auch das Ziehen in Texte. **Stresstest** (Profil-Build, 60 Hz, 1279 × 766) mit 1200 Elementen, davon zusätzlich 100 Link-Karten mit Vorschaubild und 100 Datei-Karten: Verschieben 100 % im Budget (p95 1,8 ms, p99 3,6 ms), Zoomen 100 % (p95 1,5 ms, höchstens 7,8 ms), Board steht nach 0,07 s, PDF scharf nach 0,10 s, Speicher 247 MB (höchstens 323 MB). Tests: Suche in Daten und ⌘K. Offen: Windows | 07.12.2026 |
| 7 iPhone | Erneut verschoben (auf deinen Wunsch). Kommt zusammen mit Phase 2, Schritt 9, sobald das iPhone dran ist. | 07.12.2026 |
| 8 Windows, Abschluss | **Windows-Build** über GitHub (Lauf 47929041460) grün: Prüfung, Tests und Build; Installation „Erry-Windows-Installation“ (17 MB) liegt als Download beim Lauf bereit. Windows-Stellen im neuen Code durchgesehen: Dateien und Drive-Dateien öffnen über den Explorer (Drive für Desktop als eigenes Laufwerk mit „Meine Ablage“/„My Drive“), Links über den Standardbrowser, Kürzel mit Strg statt ⌘, Datei-Karten ohne Vorschaubild (nur Kürzel). **Offen, nur auf deiner Seite prüfbar:** alle Schritte am PC durchgehen, Stresstest auf dem PC, eine Woche Alltagstest mit dem Eingang auf Mac und Windows | 07.12.2026 |

## Feedback-Runde 1 (07.12.2026)

Dein erstes Feedback nach dem Ausprobieren am Mac. Wird vor Phase 4 abgearbeitet, der Reihe nach.

**Fehler**

1. **Einfügen aus „Paste“:** Im Text kommt nur ein „v“, auf dem Board nichts. Paste drückt ⌘V künstlich, Erry bemerkt die ⌘-Taste dabei nicht.
2. **Kopieren aus Text-Seiten** verliert Aufzählungen, Überschriften und Fett. Erry legt künftig formatierten Text (HTML) und Klartext mit Aufzählungszeichen in die Zwischenablage.
3. **Textfeld auf dem Board** wächst erst nach dem Abwählen mit, nicht schon beim Schreiben.

**Gefühl**

4. **Auswahlrahmen dezenter:** Im dunklen Modus sind Rahmen und Griffe fast weiß und zu auffällig.
5. **Weiches Öffnen und Schließen** für die Eingangs-Spalte und die rechte Leiste (wie die Seitenleiste).
6. **Ziehen mit Live-Bewegung:** Beim Umsortieren (Aufgaben, Seiten, Projekte) rücken die anderen Einträge schon während des Ziehens zur Seite.

**Bedienung**

7. **Bilder im Text** mit Griffen frei skalieren (statt „Kleiner“/„Volle Breite“). Das Bild bleibt ein eigener Absatz.
8. **Vorschau in Erry:** Doppelklick auf Bild, PDF oder Datei zeigt sie groß in Erry, mit Knopf „Öffnen“ fürs eigene Programm. Leertaste öffnet die Übersicht von macOS (Quick Look), wie im Finder; Leertaste gedrückt halten und ziehen verschiebt weiter das Board.
9. **Seitenleiste:** Projekte lassen sich aufklappen und zeigen ihre Seiten (Boards, Texte) zum direkten Öffnen.
10. **Zurück und Vor:** Pfeile in der Topbar und ⌘[ / ⌘], wie im Browser.
11. **Rechte Leiste mit Reitern:** Einstellungen, Aufgaben und Termine teilen sich die Leiste rechts; oben wechselt man zwischen ihnen.

| Punkt | Ergebnis | Datum |
|---|---|---|
| 1 Einfügen aus „Paste“ | Ursache per Protokoll gefunden: Paste meldet am künstlichen ⌘V nur „⌘ gedrückt“, nicht welche ⌘-Taste (links/rechts); Flutter wertet nur Letzteres aus und sah ein „v“. Erry ergänzt jetzt vor der Verteilung die linke Taste (auch für ⇧, ⌥, ⌃) und lässt sie danach wieder los (Swift, `MainFlutterWindow.tastenBeobachten`). Protokoll wieder entfernt. Von dir mit Paste geprüft: geht im Text und auf dem Board | 08.12.2026 |
| 2 Formatiert kopieren | ⌘C/⌘X in Text-Seiten legen HTML (Überschriften, Listen mit Einzug, fett/kursiv/unterstrichen/durchgestrichen, Links), Klartext mit •, Nummern, ☐/☑ und Tab-Einzug sowie Errys eigenes Format in die Zwischenablage. Innerhalb von Erry kommen mehrere Zeilen oder Listen damit samt Format an (neue IDs, ohne Aufgaben-Verbindung). Test: HTML und Klartext. Offen: in Word, Pages, Notizen ausprobieren | 07.12.2026 |
| 3 Textfeld wächst | Beim Tippen meldet das Textfeld seine Höhe, das Board zeigt Rahmen und Fläche sofort in der neuen Größe (nur Vorschau, gespeichert wird beim Abschluss wie bisher, ein ⌘Z-Schritt) | 07.12.2026 |
| 4 Auswahl dezenter | Dunkler Modus: Rahmen und Griffe in #A4A4AC (wie `text-2`) statt fast Weiß, Saum Schwarz 40 % statt 80 %; Saum in beiden Modi 1 statt 2; Griffe in `flaeche` gefüllt statt weiß. STIL.md angepasst | 08.12.2026 |
| 5 Weiches Öffnen | Eingangs-Spalte gleitet wie die Seitenleiste auf und zu (gleiche Dauer und Kurve); die rechte Leiste tat das schon | 08.12.2026 |
| 6 Umsortieren | Bisher ging Umsortieren nur über das Menü („Nach oben/unten“ bei Projekten). Neu: Baustein `ErrySortierbar` in erry_ui für Listen und Raster. Der gezogene Eintrag hebt sich an (1,02, Schatten, Fläche `karte`) und folgt dem Zeiger, sein Platz bleibt frei, die anderen gleiten schon beim Ziehen zur Seite (200 ms), beim Loslassen gleitet er an seinen Platz (150 ms). Jeder Eintrag merkt selbst, dass er wandert, deshalb klappt es auch im Raster. Eingebaut für Projekte in der Seitenleiste (innerhalb eines Bereichs), Seiten-Karten in der Übersicht und Aufgaben (samt Unteraufgaben, innerhalb ihrer Ebene; nicht beim Tippen). Gespeichert wird nur der neue Reihenfolge-Schlüssel des Verschobenen (sync-freundlich). STIL.md 11 ergänzt. Test: Live-Bewegung und neue Nachbarn. Offen: Gefühl in der echten App; Projekte in einen anderen Bereich ziehen, Aufgaben unter eine andere Aufgabe ziehen und Seiten-Tabs in der Topbar gehen noch nicht | 08.12.2026 |
| 7 Bilder im Text | Griffe wie auf dem Board an der rechten Kante und unten rechts (beim Hover oder ausgewählt); Ziehen ändert die Breite live, Höhe proportional, 15 % bis volle Lesebreite, nie größer als das Bild; Loslassen speichert als ein ⌘Z-Schritt. „Kleiner“ im Menü entfällt, „Volle Breite“ bleibt. Nur die Griffe nehmen Zeiger an, Klicken und Markieren gehören weiter dem Editor. Test: Ziehen mit der Maus | 08.12.2026 |
| 8 Vorschau | Doppelklick auf Bild, PDF, Datei- oder Link-Karte (Board, Text-Seite, Eingang) und Menü „Vorschau“ zeigen sie groß in Erry: Bilder zoombar, PDFs alle Seiten, Dateien mit großer Quick-Look-Vorschau, Links mit Bild, Titel, Beschreibung, Adresse (560 breit). Oben „Öffnen“ (Links: „Im Browser öffnen“, verknüpfte: „Im Drive öffnen“); Escape, Leertaste oder Klick daneben schließen. ⌘O öffnet weiter direkt. **Leertaste** (Board: kurz tippen bei einer gewählten Karte, halten und ziehen verschiebt weiter; Text-Seite: bei gewähltem Bild/Link/Datei) zeigt Dateien in der Übersicht von macOS (Quick Look, Swift `QLPreviewPanel`), noch einmal Leertaste schließt; Links und Windows bekommen die Vorschau in Erry. Test: Vorschau aus dem Menü, Escape. Offen: Leertaste im Eingang; PDF-Ansicht und Quick Look nur im Code geprüft (fehlen im Widget-Test) | 08.12.2026 |
| 9 Projekte aufklappen | Chevron rechts im Projekt-Eintrag der Seitenleiste (dreht sich beim Aufklappen); darunter die Seiten des Projekts mit Board- bzw. Text-Symbol, eingerückt, die offene hervorgehoben. Klick öffnet die Seite, Ziehen sortiert sie um (wie in der Übersicht). Welche Projekte offen sind, merkt sich jedes Gerät. Test: auf- und zuklappen, Seite öffnen | 08.12.2026 |
| 10 Zurück und Vor | Pfeile oben rechts in der Seitenleiste neben der Ampel (eingeklappt: in der Topbar), ⌘[ / ⌘] (Windows: Alt+← / Alt+→), Menü „Darstellung“ und die Seitentasten der Maus. Der Verlauf gilt für die laufende Sitzung (höchstens 50 Schritte); gleiche Ziele hintereinander zählen einmal, ein neuer Weg löscht das „Vor“. Test: Zurück, Vor, neuer Weg | 08.12.2026 |
| 11 Rechte Leiste mit Reitern | Gebaut und nach dem Ausprobieren auf deinen Wunsch zurückgenommen: rechts bleibt nur das Einstellungs-Panel der Boards, Aufgaben und Termine öffnen wieder als schwebende Panels | 08.12.2026 |
| 6b Ziehen auf dem Board | Elemente sprangen beim Verschieben, Größe ändern und Drehen erst beim Loslassen an den neuen Platz: Die Vorschau wurde zwar laufend berechnet, aber nicht neu gezeichnet. Die Szene meldet jetzt jede Änderung, beide Maler zeichnen sofort neu. Test: Szene meldet die Vorschau | 08.12.2026 |
| 12 Größer wie Freeform | Auf Wunsch nach den Vergleichsbildern (100/115/125 %): ganze Oberfläche samt Board am Mac und unter Windows um 1,15 vergrößert. Umgesetzt ganz unten in der App (eigenes Binding: größeres Pixelverhältnis, Mausumrechnung, Lage für die Texteingabe), damit alles scharf bleibt und kein Widget angepasst werden muss. Drag & Drop rechnet in einer Kopie von super_drag_and_drop um (tools/fremd). Ampel in Swift mitvergrößert. Tests laufen weiter in 1. Offen: Ziehen aus dem Finder, aufs Board und in den Finder in der echten App prüfen; Akzent-Auswahl (Taste halten) beim Tippen. Danach auf Wunsch zurück auf 100 %; der Mechanismus bleibt, der Faktor steht auf 1 | 08.12.2026 |
