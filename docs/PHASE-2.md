# Erry – Plan für Phase 2: Board v1

**Stand:** 06.12.2026
**Status:** Freigegeben am 02.12.2026, Schritte 1 bis 8 und 10 (am Mac) fertig; Schritt 9 (iPhone) bewusst nach hinten gezogen (Gefühl bei Auswählen und Ziehen prüft der Nutzer)
**Grundlage:** [KONZEPT.md](KONZEPT.md) (Abschnitte 6 und 11), [STIL.md](STIL.md) (Abschnitte 2, 3 und 9), Stresstest in [PHASE-0.md](PHASE-0.md)

## Ziel

Das **Board** als Kern von Erry: frei anordnen wie in Freeform, mit dem, was dort fehlt. Am Ende legst du für ein Uni-Projekt ein Moodboard und einen Grundriss mit Notizen an, auf dem Mac und auf Windows, und siehst es auf dem iPhone.

**Drin:**
- Board-Seiten im Arbeitsmodus mit Seiten-Tabs (Rahmen steht schon aus Phase 1)
- Bilder, PDFs, Text, Formen, Haftnotizen
- Auswählen, Verschieben, Größe ändern, Drehen, Rückgängig
- Einstellungs-Panel rechts und Standards für neue Elemente
- Boards ansehen auf dem iPhone, dazu Foto hinzufügen und verschieben
- Dafür nötig: Dateien (Bilder, PDFs) im Sync über dein Drive

**Bewusst noch nicht drin:** Ebenen, benannte Stile, Papierrahmen und PDF-Export, Hilfslinien und Einrasten, Verbinder, Freihand (alles Phase 4); Eingang und Teilen-Menü (Phase 3).

## Grundsätze für den Code

- **Board-Engine in `erry_board`**, ohne Datenbank und ohne Oberfläche drumherum. Sie bekommt eine Szene und meldet Operationen zurück. So ist sie einzeln testbar.
- **Aus dem Stresstest übernehmen wir die Technik** (eine Zeichenschicht, Raster-Index, Detailstufen, Bild-Cache mit Budget), nicht den Code.
- **Jede Änderung ist eine Operation** (KONZEPT.md, 6): dieselbe für Rückgängig, Speichern und Sync. Beim Ziehen wird erst am Ende gespeichert.
- **Der Stresstest bleibt der Maßstab:** Nach den Schritten 2, 5 und 6 wird gemessen. Ziele wie in Phase 0.
- **Nach jedem Schritt:** Tests, Bilder im Chat, neueste App in /Applications, bei Bedarf ein Windows-Build.

## Ablauf

```
1 Board-Daten: Elemente, Operationen, Sync
2 Engine: Kamera, Zeichnen, Raster, Eingabe
3 Elemente: Text, Haftnotiz, Form
4 Auswählen und Bearbeiten, Rückgängig
5 Dateien und Bilder
6 PDFs
7 Einstellungs-Panel und Standards
8 Werkzeugpalette, Tastenkürzel, Feinschliff
9 iPhone: Boards ansehen
10 Vorschau, Suche, Abschluss
```

### Schritt 1: Board-Daten

- Neue Tabelle für Board-Elemente (Schema 5, geprüfte Migration): Seite, Art, Position, Größe, Drehung, Reihenfolge, Stil-Felder, Inhalt
- Jedes Feld synchronisiert einzeln („letzter gewinnt“), so stören sich zwei Geräte nicht, wenn eines verschiebt und das andere die Farbe ändert
- Operationen mit Vorher und Nachher, daraus Rückgängig und Wiederholen
- Gelöschte Elemente in den Papierkorb (wie alles in Erry)

**Fertig, wenn:** Die Sync-Simulation mit Board-Elementen auf drei Geräten immer denselben Stand ergibt.

### Schritt 2: Engine

- Kamera: Verschieben mit zwei Fingern, Pinch-Zoom zum Zeiger, Maus mit Leertaste, Zoom-Kürzel
- Eine Zeichenschicht für den Inhalt, darüber eine leichte Schicht für Auswahl und Griffe
- Räumlicher Index: nur Sichtbares zeichnen, Klicks schnell zuordnen
- Punkt-Raster alle 22, beim Herauszoomen ausgedünnt (STIL.md, 9)
- Werkzeug-Zustandsautomat für Trackpad, Maus, Touch und Tastatur

**Fertig, wenn:** Ein leeres und ein volles Board sich so weich bewegen wie im Stresstest.

### Schritt 3: Elemente

- Text (frei und in Rahmen), Haftnotiz, Form (Rechteck, Ellipse, Linie)
- Text bearbeiten: Ein echtes Textfeld liegt beim Tippen exakt über dem Element (Rechtschreibung, Emoji, Diktat wie in Text-Seiten)

### Schritt 4: Auswählen und Bearbeiten

- Klick, Umschalt-Klick, Lasso; Verschieben, Größe ändern an 8 Griffen, Drehen am Drehgriff
- Duplizieren, Kopieren und Einfügen, Löschen, nach vorne/hinten
- Rückgängig und Wiederholen (⌘Z/⌘⇧Z bzw. Strg)

**Fertig, wenn:** Sich alles mit Trackpad und Maus so anfühlt wie in Freeform. Das Gefühl beurteilst du.

### Schritt 5: Dateien und Bilder

- Dateien nach Inhalt erkannt (gleiche Datei nur einmal), lokal gespeichert und als normale Dateien im Drive (Erry/dateien)
- Bilder per Ziehen aus Finder/Explorer/Browser, Einfügen und Auswahl-Dialog
- Detailstufen und Bild-Cache mit festem Speicherbudget; HEIC bekommt eine JPEG-Kopie für Windows
- Auf dem iPhone Originale nur bei Bedarf laden

### Schritt 6: PDFs

- PDF aufs Board: eine Seite oder alle Seiten nebeneinander
- Kacheln, die beim Hineinzoomen scharf nachgerendert werden

### Schritt 7: Einstellungs-Panel und Standards

- Panel rechts, 280 breit, ein- und ausblendbar (STIL.md, 2)
- Abschnitte: Text, Füllung, Rahmen, Schatten und Deckkraft, Position/Größe/Drehung als Zahlen, Sperren
- Mehrfachauswahl zeigt „gemischt“
- „Als Standard festlegen“ pro Elementtyp, für die App oder das Projekt

### Schritt 8: Werkzeugpalette und Feinschliff

- Werkzeugpalette aus Glas unten mittig: Auswahl, Text, Notiz, Form, Bild
- Tastenkürzel für Werkzeuge und Zoom, Kontextmenü auf Elementen
- Ansicht pro Seite merken (nur auf diesem Gerät)

### Schritt 9: iPhone

*Am 06.12.2026 hinter Schritt 10 gezogen: erst Desktop fertig, dann iPhone.*

- Boards ansehen, verschieben, zoomen
- Foto hinzufügen (Kamera, Fotos), Elemente verschieben; kein Einstellungs-Panel

### Schritt 10: Vorschau, Suche, Abschluss

- Vorschaubild des Boards auf der Seiten-Karte in der Übersicht
- Board-Texte und Dateinamen in der Suche
- Stresstest mit der echten Engine auf Mac und Windows, Alltagstest

**Fertig, wenn:** Du ein echtes Uni-Projekt eine Woche lang auf dem Board bearbeitet hast, ohne Datenverlust und ohne Ruckeln.

### Stresstest mit der echten Engine (Mac, 06.12.2026)

Profil-Build, 60 Hz (Budget 16,7 ms), Fenster 1800 breit, Board-Fläche 1279 × 766 (Seitenleiste und Panel offen, Glas-Palette sichtbar). Stress-Board wie in Phase 0: 1000 Elemente, davon 300 Fotos 4000 × 3000 (JPEG) und 80 Planseiten A1, dazu Notizen, Texte, Formen. Starten im Ordner `app`: `flutter run --profile -d macos -t stresstest/stresstest.dart`. Die Testdaten (1,3 GB) liegen im App-Ordner unter `stress` und werden beim nächsten Lauf wiederverwendet.

| Messung | Ziel | Phase 0 (Spike) | Echte Engine |
|---|---|---|---|
| Verschieben: Bilder im Budget | 95 % | 100 % (p95 1,9 ms) | 100 % (p95 3,7 ms, p99 4,5 ms) |
| Zoomen 5 % bis 400 %: Bilder im Budget | 95 % | 100 % (p95 5,8 ms) | 100 % (p95 2,3 ms, p99 3,5 ms, einzelner Ausreißer 13,7 ms) |
| Speicher | unter 1,5 GB | 236 MB | 252 MB (höchstens 309 MB) |
| Board steht | unter 1 s | 0,06 s | 0,07 s |
| PDF scharf nach Hineinzoomen (300 %) | unter 0,5 s | 0,08 s | 0,15 s |

Auch p99 liegt unter 8,3 ms, reicht also für 120 Hz. Die echte Engine kostet beim Verschieben etwas mehr als der Spike (Schatten, Rahmen, Textstile, Auswahl-Schicht), bleibt aber weit im Budget. Offen: Windows und iPhone.

## Was du in Phase 2 tun musst

- Das Gefühl beurteilen: Verschieben, Zoomen, Auswählen (ab Schritt 2 und 4)
- Echte Bilder und Pläne aufs Board legen (ab Schritt 5)
- Rückmeldungen zum Einstellungs-Panel (Schritt 7)

## Ergebnisse

| Schritt | Ergebnis | Datum |
|---|---|---|
| 1 Board-Daten | Fertig. erry_core: `BoardElement` (Text, Notiz, Form, Bild, PDF; Geometrie, Drehung, Reihenfolge, Inhalt, Datei, Stil), `BoardOperation` mit Vorher/Nachher nur der geänderten Felder, `Verlauf` für Rückgängig/Wiederholen (200 Schritte). erry_data: Tabelle `elemente` (Schema 5, geprüfte Migration), jeder Stil-Wert einzeln im Sync (`s.<name>`), Operationen in einer Transaktion. Tests: Anlegen/Ändern/Löschen und alles zurück; Mac verschiebt und PC färbt gleichzeitig – beides bleibt; 3 Geräte mit je 60 zufälligen Operationen offline – überall dasselbe Board. Gefunden und behoben: offline gleichzeitig angelegte Elemente bekamen denselben Reihenfolge-Schlüssel und lagen je Gerät anders; jetzt entscheidet bei Gleichstand die Kennung (auch bei Projekten, Seiten, Aufgaben). | 02.12.2026 |
| 2 Engine | Fertig. erry_board: Kamera (Zoom 5–800 % um den Zeiger, Tastatur-Stufen, Alles zeigen), Raster-Index (Zellen 512), Szene mit Treffern auch bei gedrehten Elementen, eine Zeichenschicht (Notizen mit leichtem Schatten ohne Weichzeichner, Text, Formen; Bild/PDF als Platzhalter), Punkt-Raster mit Ausdünnen, Text-Zwischenspeicher, bei sehr kleinem Zoom Balken statt Buchstaben. Eingabe: Trackpad (zwei Finger, Pinch), Mausrad (mit ⌘/Strg Zoom), Leertaste oder mittlere Taste zum Ziehen, Touch (ein Finger schiebt, zwei zoomen), ⌘+/⌘−/⌘0/⇧1 mit 200 ms Übergang. Neue Board-Werte in STIL.md, 9 (Zoom, Raster-Punkte, Notizfarben, Text, Formen) als `ErryBoard`-Tokens. In der App ersetzt das Board den Platzhalter; Beispiel-Modus hat ein Moodboard. Gemessen: 1000 Elemente, 1,25 ms pro Bild beim Verschieben (Budget 8,3 ms bei 120 Hz). Offen: dein Gefühlstest mit Trackpad und Maus. | 02.12.2026 |
| 3 Elemente | Fertig. Werkzeugpalette aus Glas unten mittig (Auswahl, Text, Notiz, Rechteck, Ellipse, Linie; Tasten V/T/N/R/O/L, Esc), Anlegen per Klick in Standardgröße oder per Aufziehen mit gestrichelter Vorschau, danach zurück zur Auswahl. Doppelklick auf freie Fläche legt Text an, Doppelklick auf Text/Notiz bearbeitet. Echtes Textfeld exakt über dem Element (gleiche Schrift über eine gemeinsame Funktion, mitgezoomt und mitgedreht), fertig mit Klick daneben, Esc oder ⌘↩; Text wächst in der Höhe, leerer Text verschwindet. ⌘Z/⌘⇧Z über den Verlauf; im Textfeld gehören ⌘Z und Buchstaben dem Text. Linien in jede Richtung, Treffer entlang der Linie. Neue Werte in STIL.md, 9 (Standardgrößen, Vorschau, Textfeld). Gefunden und behoben: nach dem Bearbeiten hatte das Board keinen Tastatur-Fokus mehr (⌘Z ging ins Leere). | 02.12.2026 |
| 4 Bearbeiten | Fertig. Klick wählt, ⇧-Klick fügt hinzu/entfernt, Lasso auf freier Fläche, ⌘A. Ziehen verschiebt die Auswahl mit Live-Vorschau (gespeichert erst beim Loslassen, kein Zurückspringen), 8 Griffe für die Größe (⇧ proportional; die feste Seite bleibt auch bei gedrehten Elementen stehen), Mehrfachauswahl skaliert als Gruppe, Drehgriff (⇧ rastet in 15°), Linien mit zwei Endpunkt-Griffen. Passende Mauszeiger über den Griffen. ⌫ löscht (Papierkorb), ⌘D dupliziert, ⌘C/⌘X/⌘V (Text zusätzlich als normaler Text in der Zwischenablage), Pfeile schubsen (⇧ 10), ⌘⇧F nach vorne, ⌘⇧B nach hinten (wie Keynote, weil Klammern auf der deutschen Tastatur umständlich sind), Esc hebt die Auswahl auf. Alles rückgängig machbar. Werte für Rahmen, Griffe und Drehgriff in STIL.md, 9. Tests: Geometrie (6), kompletter Ablauf in der App mit Verschieben, Größe, Drehen, Rückgängig, Lasso, Löschen, Duplizieren, nach hinten, Schubsen. | 02.12.2026 |
| 5 Dateien und Bilder | Fertig, Gefühlstest offen. erry_data: Dateien nach Inhalt (Name = SHA-256 + Endung, gleiche Datei nur einmal, nie halbe Dateien, nichts wird gelöscht), lokal im App-Datenordner unter `dateien`, im Drive als normale Dateien unter `Erry/dateien`. Jedes Gerät lädt seine fehlenden Dateien hoch; Mac und Windows holen fehlende vorab, das iPhone nur, was es gerade zeigt. Aus dem Drive wird nur übernommen, was zur Prüfsumme passt. erry_board: Bildspeicher mit Detailstufen 256/1024/2048/4096 (dekodiert nur so groß wie auf dem Bildschirm nötig, beim Hineinzoomen schärfer nachgeladen, bis dahin die vorhandene Stufe), festes Budget (256 MB, iPhone 96 MB), zuletzt Gewünschtes zuerst. In der App: Bild-Knopf in der Palette und Taste B (Auswahl-Dialog), ⌘V (Bilder in der Zwischenablage haben Vorrang; Erry schreibt beim Kopieren immer Text hinein, damit kein altes Bild übrig bleibt), Hineinziehen aus Finder, Explorer und Browser. HEIC und TIFF bekommen auf Mac/iPhone eine JPEG-Kopie (Ausrichtung eingerechnet), das Original wird mit abgelegt (`s.original`). Der Dateiname steht im Element (für die Suche in Schritt 10). Bilder skalieren proportional, mit ⇧ frei. Beispiel-Modus: Materialbilder (Terrazzo, Eiche, Bouclé) aus Code gemalt. Neue Werte in STIL.md, 9. Tests: Ablage, Hochladen/Holen über zwei Geräte, verfälschte Datei, Stufen und Budget, fehlende Datei, Moodboard mit geladenen Bildern. Gefunden und behoben: Laden wartete auf sich selbst (hing); Bilder kamen nie beim Maler an. Selbst geprüft: Bilder im Moodboard, HEIC→JPEG mit demselben Swift-Code. Nicht selbst prüfbar (macOS lässt Dialog, Einfügen und Ziehen im Hintergrund nicht zu): bitte testen. Nebenbei: Der Phase-0-Prototyp nutzt eine ältere desktop_drop-Version, damit die Pakete zusammenpassen. | 03.12.2026 |
| 6 PDFs | 03.12.2026 | PDFs wie Bilder einfügen (Dialog/B, ⌘V, Hineinziehen); bei mehreren Seiten Frage „Erste Seite“ oder „Alle N Seiten“ nebeneinander. Datei nach Inhalt (wie Bilder), Element `pdf` mit `stil.seite`, längere Seite höchstens 842 (A4 in Punkten). Rendern mit pdfrx (PDFium): ganze Seite bis 2048 px in Stufen, darüber nur sichtbare Kacheln à 1024 px bis 16384 px Seitenbreite, gemeinsamer Grafik-Speicher mit Budget (Mac/Windows 192 MB, iPhone 64 MB). Beispiel-Moodboard hat einen Grundriss als PDF. Tests: Stufen und Kacheln im Board-Paket; das Rendern selbst nur in der App geprüft (im Widget-Test fehlt PDFium). |
| 7 Einstellungs-Panel | Panel rechts (280, Rahmen-Material, Haarlinie), Knopf in der Topbar blendet es ein und aus (auf diesem Gerät gemerkt), nicht auf dem iPhone. Abschnitte einklappbar: Text (Schrift aus sechs mitgelieferten: Inter, Newsreader, Jost, Syne, JetBrains Mono, Caveat; Größe, Gewicht 100–900 im Bereich der Schrift, Farbe, Zeilen- und Zeichenabstand, Ausrichtung, vertikal, Innenabstand), Füllung, Rahmen (Stärke, Linie/Strich/Punkt, Ecken, Farbe), Schatten und Deckkraft, Position/Größe/Drehung als Zahlen, Sperren. Farben aus der neuen Board-Palette (STIL.md, 9) oder als Hex. Mehrfachauswahl zeigt „gemischt“. Jede Änderung ist ein Rückgängig-Schritt; Text-Elemente wachsen mit. Gesperrtes lässt sich auswählen, aber nicht bewegen, löschen oder bearbeiten. „Als Standard festlegen“ für dieses Projekt oder alle Projekte: neue Tabelle `standards` (Schema 6, geprüfte Migration), jeder Wert einzeln im Sync; neue Elemente, Bilder und PDFs bekommen den Standard (Projekt vor App). Noch offen: Schriftwahl (welche Schriften Erry mitliefert, STIL.md, 14). Tests: Panel in der App (Farbe, Größe, Standard, Sperren, gemischt, ausblenden), Standards mit zwei Geräten. | 03.12.2026 |
| 8 Feinschliff | Fertig. Werkzeugpalette in Gruppen mit Haarlinien, Hinweise beim Darüberfahren (Name und Taste), rechts die Zoom-Anzeige in Prozent mit Zoom-Menü. Kontextmenü per Rechtsklick auf Elementen (Text bearbeiten, Kopieren, Ausschneiden, Duplizieren, Nach vorne/hinten, Sperren/Entsperren, Papierkorb) und auf freier Fläche (Einfügen, Alles auswählen, Alles zeigen), jeweils mit den Kürzeln daneben. Menüs geben den Tastatur-Fokus danach ans Board zurück. Jede Board-Seite merkt sich auf diesem Gerät ihren Ausschnitt (Mitte und Zoom) und öffnet wieder dort; beim ersten Öffnen wie bisher „Alles zeigen“. Gefunden und behoben: Zahlenfelder ohne Einheit (Gewicht) saßen etwas zu hoch. Test: Rechtsklick, Sperren/Entsperren, Menü auf freier Fläche, Zoom-Menü, Ausschnitt nach Seitenwechsel wieder da. Langes Drücken fürs Menü auf dem iPhone folgt in Schritt 9. | 04.12.2026 |
| 9 iPhone | | |
| 10 Abschluss | Am Mac fertig, Alltagstest und Windows offen. **Vorschau:** Board-Seiten zeigen auf ihrer Karte in der Übersicht ein kleines Abbild, mit derselben Engine gezeichnet (eingepasst, 12 Rand, ohne Punktraster, Texte bei sehr kleinem Zoom als Balken). Nichts wird gespeichert oder synchronisiert, die Vorschau ist immer aktuell; leere Boards zeigen weiter das Symbol. Bilder und PDF-Seiten teilen sich für alle Vorschauen einen kleinen Speicher (32 bzw. 16 MB). **Suche:** Texte, Notizen sowie Namen von Bildern und PDFs zählen zum Inhalt ihrer Board-Seite (Formen nicht). Ein Treffer öffnet das Board, der Ausschnitt zeigt die Fundstelle. Schema 7: Such-Trigger auf den Elementen, nur bei Änderungen an Inhalt oder Papierkorb (Verschieben kostet nichts), Index beim Umstellen neu aufgebaut; alle Migrationspfade geprüft. Deine Datenbank ist umgestellt. **Stresstest mit der echten Engine** (`app/stresstest`, eigene Datenbank und eigener Ordner, siehe unten). | 06.12.2026 |
