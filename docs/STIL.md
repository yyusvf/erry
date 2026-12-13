# Erry – Visueller Stil

**Stand:** 30. November 2026
**Status:** Heller Modus festgelegt. Der Dunkelmodus ist ein Entwurf und wird noch visuell geprüft.
**Visuelle Referenz:** [Erry Materialstudie](https://claude.ai/artifact/Ap7WovDzfnmAQm83LG9N2s), Variante **D · Erry**

Dieses Dokument ergänzt [KONZEPT.md](KONZEPT.md) und legt fest, wie Erry aussieht und sich bewegt. Alle Werte sind logische Pixel (Flutter), sofern nicht anders angegeben.

---

## 1. Grundsätze

1. **Neutral.** Farbe gehört den Inhalten auf dem Board, nicht der Oberfläche.
2. **Ruhige Struktur, Eye Candy nur im Schwebenden.** Rahmen und Flächen sind still. Glas, Blur und Glow gibt es nur bei Dingen, die über dem Inhalt schweben.
3. **Gleich auf Mac und Windows.** Erry hat einen eigenen Look und baut keine Systemoptik nach.
4. **Leistung vor Effekt.** Blur nur auf kleinen Flächen. Das Board muss immer flüssig bleiben.

Herkunft der Mischung: die Aufteilung aus Variante C (angedockt, Haarlinien), der Charakter aus B (Rahmen, weiße Aktiv-Karten) und das Glas aus A (Blur, Glow-Rand).

---

## 2. Aufbau des Fensters

```
┌──────────────┬──────────────────────────────────────────────┐
│ ● ● ●        │ ▯ ‹ Entwerfen 3  Moodboard  Grundriss + [4/9]│ ← Topbar 46
│              ├──────────────────────────────────────────────┤
│ Heute        │                                              │
│ Eingang      │                 Board / Seite                │
│ Suchen       │                                              │
│              │        ╭───────────────────────────╮         │
│ Uni          │        │ Werkzeugpalette (Glas)    │         │
│ ▣ Entwerfen 3│        ╰───────────────────────────╯         │
└──────────────┴──────────────────────────────────────────────┘
  Seitenleiste 240
```

- **Seitenleiste** links, volle Fensterhöhe, 240 breit (per Ziehen 200 bis 320 verstellbar), einklappbar auf 0. Sie ist durch eine Haarlinie vom Rest getrennt.
- **Topbar** über dem Inhaltsbereich, 46 hoch, durch eine Haarlinie vom Board getrennt.
- **Einstellungs-Panel** des Boards rechts, 280 breit, angedockt wie die Seitenleiste, mit Rahmen-Material und Haarlinie. Es ist bewusst nicht aus Glas: Eine große Glasfläche über dem bewegten Board wäre zu teuer.
- **Zurück und Vor** (Feedback-Runde 1): zwei Pfeil-Knöpfe rechtsbündig in der obersten Zeile der Seitenleiste, auf einer Höhe mit der Ampel (die Zeile ist so hoch wie die Topbar, auch unter Windows). Bei eingeklappter Seitenleiste stehen sie in der Topbar rechts neben dem Seitenleisten-Knopf. Ohne Verlauf in die Richtung sind sie gedimmt.
- **Projekte aufklappen** (Feedback-Runde 1): rechts im Projekt-Eintrag ein Chevron 14 in `text-3` (zu: nach rechts, auf: nach unten, 120 ms gedreht). Aufgeklappt stehen darunter die Seiten des Projekts, 24 eingerückt, mit Board- bzw. Text-Symbol in `text-2`; die offene Seite ist Aktiv-Karte. Welche Projekte aufgeklappt sind, merkt sich jedes Gerät.
- **Klappt die Seitenleiste ein**, wächst das Board. Auf dem Mac wandern die Fensterknöpfe dann in die Topbar links.
- **Mac:** Das Fenster hat keine eigene Titelleiste. Die Ampel-Knöpfe sitzen oben links in der Seitenleiste.
- **Windows:** Eigene Fensterknöpfe (Minimieren, Maximieren, Schließen) sitzen rechts in der Topbar, je 46 × 46, im Erry-Stil. Beim Hover über „Schließen“ wird die Fläche rot, wie es unter Windows üblich ist. Snap-Layouts von Windows 11 werden unterstützt.
- **Doppelklick auf eine freie Stelle der Topbar** maximiert das Fenster.

---

## 3. Ebenen

| Ebene | Was | Material | Schatten |
|---|---|---|---|
| 0 · Rahmen | Seitenleiste, Topbar, Einstellungs-Panel | deckend `rahmen` | keiner, Trennung durch Haarlinie |
| 1 · Fläche | Board, Text-Seite, Übersicht, Heute | deckend `flaeche` | keiner |
| 2 · Schwebend | Werkzeugpalette, Aufgaben- und Termin-Panel, Kontextmenüs, Tooltips, Abstands-Chips auf dem Board | Glas | `schatten-schwebend` |
| 3 · Overlay | Dialoge, Schnellsuche (⌘K / Strg+K) | Glas stark | `schatten-overlay`, dahinter ein Schleier mit Blur |

Was aktiv ist (Projekt in der Seitenleiste, Tab, gedrückter Knopf, gewählte Option), wird auf jeder Ebene zur **Aktiv-Karte**.

---

## 4. Material-Rezepte

| Rezept | Werte |
|---|---|
| **Haarlinie** | `linie`, immer genau 1 Bildschirmpixel (in Flutter `1 / devicePixelRatio`) |
| **Aktiv-Karte** | Füllung `karte` · Kante 0,5 in Schwarz 6 % · Schatten 0/1/2 in Schwarz 6 % |
| **Glas** | Füllung `glas` · Blur-Sigma 20 · Sättigung 1,7 · Glow-Rand · Außenkante 1 Bildschirmpixel in Schwarz 8 % · `schatten-schwebend` |
| **Glas stark** | Füllung `glas-stark` · Blur-Sigma 30 · Sättigung 1,7 · Glow-Rand · Außenkante wie Glas · `schatten-overlay` |
| **Glow-Rand** | innen oben 1 in `glow-rand`, dazu innen umlaufend 0,5 in `glow-rand` mit 60 % Deckkraft |
| **Schleier** (hinter Dialogen) | Füllung `schleier` · Blur-Sigma 8 |
| `schatten-schwebend` | 0/2/6 in Schwarz 5 % + 0/14/34 in Schwarz 10 % |
| `schatten-overlay` | 0/2/6 in Schwarz 5 % + 0/28/70 in Schwarz 18 % |

Schatten sind als x/y/Unschärfe angegeben.

**Regeln für Glas**
- Der Blur ist immer auf die Form des Elements begrenzt, in Flutter mit `BackdropFilter` innerhalb eines `ClipRRect`.
- Keine großen Glasflächen: Nichts aus Glas ist breiter als 360 oder höher als 480, Dialoge und die Schnellsuche ausgenommen.
- Bricht beim schnellen Verschieben des Boards die Bildrate ein, fällt Glas für die Dauer der Bewegung auf eine deckende Füllung zurück (`glas-deckend`).
- Ist die Systemeinstellung „Transparenz reduzieren“ (macOS) aktiv oder sind die Transparenzeffekte (Windows) aus, ist Glas immer deckend.

---

## 5. Farben

| Token | Hell | Dunkel (Entwurf) | Verwendung |
|---|---|---|---|
| `rahmen` | #EFEFF1 | #1E1E21 | Seitenleiste, Topbar, Einstellungs-Panel |
| `flaeche` | #FAFAF9 | #161618 | Board, Seiten |
| `karte` | #FFFFFF | #2C2C30 | Aktiv-Karten, Eingabefelder |
| `text-1` | #1C1C1F | #ECECEE | Haupttext, Titel, aktive Icons |
| `text-2` | #5C5C64 | #A4A4AC | Nebentext, Icons |
| `text-3` | #8D8D95 | #6E6E76 | nur Platzhalter, Zähler, Metadaten, nie für Wichtiges |
| `linie` | Schwarz 8 % | Weiß 8 % | Haarlinien |
| `hover` | Schwarz 5 % | Weiß 6 % | Hover-Fläche |
| `glas` | Weiß 66 % | #26262A mit 62 % | schwebende Elemente |
| `glas-stark` | Weiß 80 % | #26262A mit 78 % | Dialoge, Schnellsuche |
| `glas-deckend` | Weiß 94 % | #26262A mit 96 % | Glas ohne Blur (Rückfall) |
| `glow-rand` | Weiß 95 % | Weiß 10 % | Lichtkante am Glas |
| `schleier` | #1C1C20 mit 10 % | Schwarz 35 % | hinter Dialogen |
| `raster` | Schwarz 18 % | Weiß 20 % | Punkt-Raster auf dem Board (Kontrast wie Freeform) |
| `auswahl` | #1C1C1F | #A4A4AC | Auswahlrahmen, Griffe, Hilfslinien |
| `halo` | Weiß 80 % | Schwarz 40 % | Saum um Auswahl und Hilfslinien |
| `ueberfaellig` | #C2483D | #E0736A | einzige Signalfarbe |
| `markierung` | `text-1` 14 % | `text-1` 24 % | Textmarkierung in Text-Seiten |

**Projekt-Punkte:** 8 gedämpfte Töne für beide Modi. Sie erscheinen nur als kleiner Punkt (7 × 7, Radius 2) in der Seitenleiste, in „Heute“ und neben dem Projekttitel.

| Ton | Salbei | Petrol | Taube | Sand | Rosé | Pflaume | Graphit |
|---|---|---|---|---|---|---|---|
| #C27B5C | #8FA684 | #4F8A8B | #7F8FA6 | #C9A86A | #C98A9B | #8C6A93 | #6E6E76 |

---

## 6. Formen und Abstände

| Radius | Wert | Für |
|---|---|---|
| `r-xs` | 4 | Kleine Vorschaubilder in Listen (Drive-Browser) |
| `r-s` | 8 | Chips, kleine Knöpfe, Tabs, Listeneinträge |
| `r-m` | 10 | Eingabefelder, Werkzeugknöpfe, Menüeinträge |
| `r-l` | 14 | Panels, Werkzeugpalette, Menüs |
| `r-xl` | 20 | Dialoge, Sheets auf dem iPhone (nur oben) |

Board-Elemente folgen nicht diesen Radien, sondern den Board-Standards (KONZEPT.md, Abschnitt 6).

**Abstände:** 4er-Raster mit 4, 8, 12, 16, 24 und 32.

**Skalierung:** Am Mac und unter Windows kann die ganze Oberfläche samt Board um einen festen Faktor vergrößert werden (`ErrySize.skalierung`, auch in MainFlutterWindow.swift). Aktuell **1** (am 08.12.2026 kurz 1,15 ausprobiert, auf Wunsch zurück auf 100 %). Die Vergrößerung sitzt ganz unten in der App (Zeichnen, Maus, Texteingabe, Drag & Drop), damit alles scharf bleibt. Auf dem iPhone gilt immer 1.

**Maße**

| Element | Maß |
|---|---|
| Seitenleiste | 240 breit (200 bis 320) |
| Topbar | 46 hoch |
| Einstellungs-Panel | 280 breit |
| Listenzeile | 30 hoch |
| Knopf | 28 hoch |
| Werkzeugknopf | 32 × 30 |
| Aufgaben-Panel | 240 breit |
| Eingangs-Spalte | 240 breit, links neben der offenen Seite |
| Karten (Übersicht, Eingang) | 220 breit, Vorschau 220 × 140 |
| Dialog | 360 breit (Standard) |
| Drive-Browser | Dialog 560 breit, Liste 360 hoch, Zeilen 36 hoch mit Vorschau 24 × 24 (Radius `r-xs`, Bilder füllend, sonst Symbol in `text-3`); Name Oberfläche `text-1`, Größe und Datum Klein `text-3` rechts; gewählte Zeilen in `markierung`, Radius `r-s` |
| Schnellsuche (⌘K) | 560 breit, oben bei 18 % der Fensterhöhe, Glas stark mit Schleier wie ein Dialog, höchstens 8 Treffer sichtbar |

---

## 7. Schrift

**Inter** (freie OFL-Lizenz) wird mit der App ausgeliefert. Ab 20 px wird die Display-Variante genutzt (optische Größe).

| Rolle | Größe | Gewicht | Zeilenhöhe | Laufweite |
|---|---|---|---|---|
| Beschriftung (Gruppen, Metadaten) | 11 | 500 | 1,3 | +1 % |
| Klein | 12 | 400 | 1,4 | 0 |
| Oberfläche (Leisten, Listen, Panels) | 13 | 400, aktiv 500 | 1,4 | 0 |
| Fließtext in Text-Seiten | 15 | 400 | 1,6 | 0 |
| Zwischenüberschrift | 17 | 600 | 1,35 | −1 % |
| Seitentitel | 22 | 600 | 1,2 | −2 % |
| Projekttitel (Übersicht) | 30 | 600 | 1,1 | −2,5 % |

- **Ziffern** stehen bündig untereinander (tabellarische Ziffern), aber nur dort, wo Zahlen untereinanderstehen: Uhrzeiten, Daten, Zähler wie „4/9“, Maße. Nicht im Fließtext, weil Inter damit auch Bindestriche verbreitert („Text - Seiten“).
- **Text-Seiten** (festgelegt 01.12.2026):
  - Lesebreite höchstens 680, mittig, Seitenränder 32
  - Überschrift 1 = Seitentitel, Überschrift 2 = Zwischenüberschrift, Überschrift 3 = Fließtext in 600
  - Abstand zwischen Absätzen 8, vor Überschriften 24, nach Überschriften 4
  - Listen und Checkboxen: Einzug 24 pro Ebene, Punkt in `text-2`, Checkbox wie bei Aufgaben (Kreis 15, erledigt gefüllt `text-2`, Text dann `text-3` durchgestrichen)
  - Zitat: Fließtext in `text-2` mit Linie 2 in `linie` links
  - Textmarkierung: `markierung` (neutral grau statt Systemblau), Cursor 2 breit in `text-1`
  - Bilder, Link- und Datei-Karten (festgelegt 07.12.2026, PHASE-3.md, Schritt 4): Bilder linksbündig, Radius `r-s`, Breite frei mit Griffen wie auf dem Board (rechte Kante und Ecke unten rechts, beim Hover oder ausgewählt; 15 % der Lesebreite bis volle Lesebreite, nie größer als das Bild selbst, Höhe proportional; Feedback-Runde 1). Link- und Datei-Karten flach (ohne Schatten) in voller Lesebreite, 64 hoch, Hintergrund `rahmen`, Haarlinie `linie` (beim Hover `text-3`), Radius `r-m`; links die Vorschau 64 × 64 (Bilder und Link-Bilder füllend, sonst Quick Look eingepasst, sonst Formatkürzel in `text-3`), daneben Name bzw. Titel (Oberfläche aktiv, `text-1`, einzeilig) und Adresse bzw. Größe (Klein, `text-3`), Innenabstand 12. Ausgewählt: Fläche in `markierung` darüber
- **Schriften auf dem Board** sind davon getrennt und frei wählbar (Board-Standards). Welche Schriften Erry dafür mitliefert, ist noch offen (Abschnitt 14).

---

## 8. Zustände

| Zustand | Darstellung |
|---|---|
| Hover | `hover`-Fläche, 120 ms |
| Gedrückt | doppelte `hover`-Fläche, Knopf skaliert auf 0,98 |
| Aktiv / ausgewählt | Aktiv-Karte |
| Fokus (Tastatur) | Ring 2 in `text-1` mit 2 Abstand plus weicher Glow 4 in `text-1` 8 % |
| Deaktiviert | Text und Icon in `text-3`, kein Hover |
| Überfällig | Datum oder Punkt in `ueberfaellig`. Der Aufgaben-Knopf in der Topbar zeigt die Zahl rot. |

---

## 9. Board-Details

- **Fläche:** `flaeche` mit Punkt-Raster (`raster`) alle 22, pro Seite abschaltbar. Beim Herauszoomen wird das Raster ausgedünnt, damit es nicht flimmert.
- **Auswahl:** Rahmen 1,25 in `auswahl` mit 1 `halo` außen herum. So ist er auf hellen und dunklen Bildern sichtbar, ohne zu dominieren.
- **Griffe:** 8 × 8, Radius 2, gefüllt in `flaeche`, Rand 1,25 in `auswahl`. Der Drehgriff ist rund (10), sitzt 20 über der Oberkante und hat dieselben Farben. Griffe bleiben auf dem Bildschirm gleich groß, egal wie gezoomt ist. Bei Mehrfachauswahl hat jedes Element einen dünnen Rahmen (1 ohne Saum) und die Gruppe die Griffe.
- **Lasso (Mehrfachauswahl):** Rahmen 1 gestrichelt in `auswahl`, Füllung `auswahl` 4 %.
- **Hilfslinien beim Einrasten:** 1 in `auswahl` mit `halo`, nur während des Ziehens, über alle bündigen Elemente. Fangbereich 6 auf dem Bildschirm (unabhängig vom Zoom); ⌘ gedrückt halten (Windows: Strg) schaltet das Einrasten aus. Gleiche Abstände zwischen zwei Nachbarn zeigen Maßlinien mit kurzen Querstrichen und einem Chip mit der Zahl (Beschriftung 11 in `text-1`, Fläche `glas-deckend`, Haarlinie `linie`, Radius `r-s`, 4 Innenabstand). Beim Größe ändern rastet nur die gezogene Kante ein, bei gedrehten Elementen nicht.
- **Anordnen:** Ab zwei ausgewählten Elementen steht oben im Einstellungs-Panel der Abschnitt „Anordnen“: links, mittig, rechts, oben, Mitte, unten (am gemeinsamen Umriss), ab drei Elementen dazu waagrecht und senkrecht verteilen. Gesperrtes bleibt liegen.
- **Board-Vorschau auf der Seiten-Karte:** das Board selbst, klein gezeichnet und eingepasst mit 12 Rand (`ErryBoard.vorschauRand`), ohne Punktraster, in den Ecken der Karte beschnitten. Leeres Board: Symbol wie bei Text-Seiten.
- **Werkzeugpalette:** Glas, unten mittig über dem Board, 16 vom unteren Rand. Gruppen (Auswahl · Text und Notiz · Formen · Rahmen · Bild) durch senkrechte Haarlinien getrennt, 20 hoch, 4 Luft zu jeder Seite. Ganz rechts die Zoom-Anzeige in Prozent (56 breit); ein Klick öffnet darüber das Zoom-Menü (Vergrößern, Verkleinern, 100 %, Alles zeigen).
- **Hinweise (Tooltips):** nach 500 ms Ruhe über einem Knopf, Glas mit Radius `r-s`, 8 über dem Knopf, Name in `text-1`, Kürzel daneben in `text-3`; einblenden 120 ms, beim Klicken weg. Nicht auf Touch-Geräten.
- **Kontextmenüs:** Kürzel rechtsbündig in `text-3` (Mac „⌘D“, Windows „Strg+D“), Gruppen durch Haarlinien mit 5 Luft getrennt. Auf dem Board: Rechtsklick wählt das Element darunter aus; Menü mit (bei einem Rahmen) Als PDF exportieren, Als Bild exportieren, Text bearbeiten, Kopieren, Ausschneiden, Duplizieren | Gruppieren (ab zwei), Gruppierung aufheben (bei Gruppen) | Nach vorne, Nach hinten | Sperren/Entsperren | In den Papierkorb. Auf freier Fläche: Einfügen, Alles auswählen | Alles zeigen | (mit Rahmen) alle Rahmen als PDF. Export-Dialog für Bilder: Format (PNG, JPG) und Auflösung (72, 150, 300 dpi) als Knopfreihen, darunter die Pixelgröße in Beschriftung `text-3`; nach dem Sichern ein Dialog mit „Im Finder zeigen“ (Windows: „Im Ordner zeigen“).
- **Zoom:** 5 % bis 800 %. Tastatur-Stufen 10, 25, 50, 75, 100, 150, 200, 400, 800 %. „Alles zeigen“ lässt 48 Rand.
- **Raster-Punkte:** Durchmesser 2 auf dem Bildschirm, unabhängig vom Zoom. Liegen sie enger als 11 auf dem Bildschirm, zählt nur jeder zweite (dann vierte usw.).
- **Notizen:** sechs gedämpfte Farben – Gelb #F3E3B5 (Standard), Rosa #F2D3D6, Grün #D5E6CF, Blau #D3E1EF, Lila #E1D7EC, Grau #E7E7EA. Text darauf in `text-1` (hell) bzw. #1C1C1F (auch im Dunkelmodus, weil die Notiz hell bleibt). Ecken 4, Schatten `schatten-schwebend` schwach (Hälfte der Deckkraft). Innenabstand 16, Schrift 15.
- **Board-Schriften** (mitgeliefert, alle variabel und unter OFL, auf Mac und Windows gleich): Inter (Grotesk, Standard), Newsreader (Serif), Jost (Geometrisch), Syne (Display), JetBrains Mono (Mono), Caveat (Handschrift). Gewicht stufenlos im Bereich der jeweiligen Schrift; Schriften mit optischer Größe folgen der Schriftgröße. Im Panel als Liste, jeder Name in seiner Schrift, die Art in `text-3`.
- **Text auf dem Board:** Inter 17, `text-1`. **Formen:** Rahmen 1,5 in `text-2`, keine Füllung.
- **Linienenden und Verbinder** (Phase 4): Je Ende keins, Pfeil, Punkt oder Strich. Pfeilspitze als gefülltes Dreieck in der Linienfarbe, Länge 4 × Linienstärke (mindestens 16), Breite 0,8 × Länge; die Linie endet unter der Spitze. Punkt: Kreis mit Radius 1,8 × Stärke (mindestens 3). Strich: Querstrich so lang wie eine Pfeilspitze. Ein Verbinder hängt an der Mitte (die Linie endet an der Kante in Richtung des anderen Endes) oder an einer Kantenmitte, wenn das Ende nah an ihr losgelassen wird (weniger als ein Viertel der kürzeren Seite entfernt); sonst gilt die Mitte. Beim Ziehen eines Linienendes über ein Element zeigt ein Rahmen in `auswahl` (1 px auf dem Bildschirm) das Ziel. Rechtwinklig geknickt heißt: ein Knick in der Mitte, waagrecht zuerst, wenn das Ende an einer linken oder rechten Kante hängt (sonst nach der längeren Richtung).
- **Update (Windows):** Gibt es auf GitHub eine neue Version, steht über dem Papierkorb ein Eintrag „Update auf 0.5.0“ mit Download-Symbol als Aktiv-Karte. Ein Klick lädt sie („Update lädt … 45 %“), installiert sie unsichtbar („Update wird installiert …“) und startet Erry neu. Bei einem Fehler: „Update erneut versuchen“ (ohne Aktiv-Karte). Ohne Update ist der Eintrag nicht da.
- **Freihand** (Phase 4): Stift mit runden Enden und Ecken, Standard 3 stark in `text-1`; Farbe, Stärke und Deckkraft wie bei Formen im Panel (Abschnitt „Strich“). Der Strich wird beim Loslassen vereinfacht (Abweichung höchstens 0,75 px auf dem Bildschirm) und als weiche Kurve durch die Mittelpunkte gezeichnet. Beim Zeichnen erscheint er sofort in seiner Farbe und Stärke. Der Radierer löscht ganze Striche, über die man klickt oder zieht (Fangradius 6 px auf dem Bildschirm); getroffene Striche werden beim Ziehen bis zum Loslassen blass (Deckkraft 0,3).
- **Standardgrößen beim Anlegen per Klick:** Text 240 breit (Höhe wächst mit dem Text), Notiz 200 × 200, Rechteck 160 × 120, Ellipse 140 × 140, Linie 160 lang, Rahmen A4 hoch (595 × 842). Wer zieht, bestimmt die Größe selbst; kleiner als 8 zählt als Klick.
- **Bilder:** beim Hinzufügen längere Seite höchstens 480 (kleinere Bilder in ihrer Pixelgröße), mehrere nebeneinander mit 16 Abstand, mittig am Ablageort bzw. in der Mitte der Ansicht. Ecken eckig, keine Rahmen. Solange ein Bild lädt oder fehlt, eine Fläche in `hover`. Größe ändern bleibt proportional, mit ⇧ frei.
- **Rahmen (Papierformate):** weißes Blatt (#FFFFFF, auch im Dunkelmodus, weil es Papier ist) mit Haarlinie in `linie` (1 auf dem Bildschirm), ungedreht, ohne Drehgriff. Formate in Druckpunkten, 1 Board-Punkt = 1 Druckpunkt: A4 595 × 842, A3 842 × 1191, A2 1191 × 1684, A1 1684 × 2384, A0 2384 × 3370 (hoch; quer vertauscht). Name darüber in Beschriftung 11 `text-2`, 6 über der Oberkante auf dem Bildschirm, höchstens so breit wie der Rahmen (sonst „…“); ohne Namen steht dort das Format bzw. „Rahmen“. Werkzeug in der Palette (Kürzel F): Klick legt A4 hoch an, Ziehen eine freie Größe. Ein neuer Rahmen liegt unter allem und nimmt auf, was mit der Mitte darin liegt. Inhalt wird an den Kanten abgeschnitten; was mit der Mitte hineingezogen oder darin abgelegt wird, gehört dazu, herausziehen löst es. Größe ändern betrifft nur den Rahmen. Einstellungs-Panel: Abschnitt „Rahmen“ mit Name, Format (A4–A0 als Knopfreihe, keiner aktiv = frei) und Ausrichtung (hoch, quer), dazu Füllung als Hintergrund.
- **PDF-Seiten:** weißes Papier (#FFFFFF, auch im Dunkelmodus, weil es Inhalt ist) mit Haarlinie in `linie`. Längere Seite beim Hinzufügen höchstens 842 (A4 hoch), kleinere Seiten in ihrer Größe; mehrere Seiten nebeneinander mit 16 Abstand. Größe ändern bleibt proportional, mit ⇧ frei. Beim Hineinzoomen werden sichtbare Teile scharf nachgerendert.
- **Datei-Karten** (jedes Format außer Bild und PDF): Karte in `karte` mit Haarlinie in `linie`, Ecken 10, leichter Schatten wie Notizen, Standardgröße 240 × 200. Oben die Vorschau (Mac: Quick Look), eingepasst mit 12 Rand auf `hover`; ohne Vorschau steht dort das Formatkürzel groß (28, Oberfläche aktiv, `text-3`). Unten eine Leiste von 56: Formatkürzel als kleines Schild (`hover`, Radius `r-s`, Klein, `text-2`), daneben Dateiname (Oberfläche aktiv, `text-1`, einzeilig mit „…“) und Größe (Klein, `text-3`). Größe ändern frei. Doppelklick öffnet im Standardprogramm.
- **Link-Karten:** gleiche Karte wie Datei-Karten (Haarlinie, Ecken 10, Schatten), Standardgröße 280 × 240. Oben das Vorschaubild der Seite, randlos und füllend beschnitten; ohne Bild steht dort die Adresse ohne „www.“ (20, Oberfläche aktiv, `text-3`) auf `hover`. Unten eine Leiste von 72 mit 12 Rand: Titel (Oberfläche aktiv, `text-1`, höchstens zwei Zeilen mit „…“), darunter die Adresse (Klein, `text-3`, einzeilig). Ohne Titel steht die volle Adresse oben. Klick wählt aus; ⌘-Klick, Doppelklick oder „Link öffnen“ im Kontextmenü öffnet im Browser.
- **Eingang:** Karten wie die Seiten-Karten der Übersicht (Vorschau auf `rahmen` mit Haarlinie, Radius `r-m`, beim Hover Linie in `text-3`), darunter Name (Oberfläche aktiv, `text-1`, einzeilig), Adresse oder Größe (Klein, `text-3`) und die Notiz (Klein, `text-2`, höchstens zwei Zeilen). Vorschau: Bilder und Link-Bilder füllend, sonst Quick Look eingepasst, sonst Formatkürzel bzw. Adresse in `text-3`. In der Eingangs-Spalte dieselben Karten in voller Spaltenbreite mit 12 Rand; sie lassen sich auf das Board ziehen (beim Ziehen die Karte mit Deckkraft 0,8).
- **Vorschau in Erry** (Feedback-Runde 1): Doppelklick auf Bild, PDF, Datei- oder Link-Karte (Board, Text, Eingang) zeigt sie groß über der App: Schleier dahinter, Glas stark, höchstens 85 % des Fensters (Links 560 breit), oben der Name (Oberfläche aktiv) und rechts „Öffnen“ (erhaben; bei Links „Im Browser öffnen“, bei verknüpften „Im Drive öffnen“) und ×. Bilder eingepasst und zoombar, PDFs alle Seiten untereinander, Dateien mit großer Quick-Look-Vorschau, Links mit Bild, Titel, Beschreibung und Adresse. Escape, Leertaste oder Klick daneben schließen. Die Leertaste zeigt Dateien auf dem Mac in der Übersicht von macOS (Quick Look), wie im Finder.
- **Vorschau beim Aufziehen:** Rahmen 1 gestrichelt in `auswahl` (wie das Lasso).
- **Textfeld beim Bearbeiten:** liegt exakt auf dem Element, gleiche Schrift; Cursor 2 in `text-1`, Markierung `markierung`.
- Board-Inhalte sind Inhalte, nicht Oberfläche: Sie dürfen farbig sein (Abschnitt 5 gilt für die Oberfläche).
- **Board-Farben** (Füllung, Rahmen, Text; im Panel als runde Felder 22, 6 pro Reihe, Abstand 8, gewählte mit Ring 2 in `auswahl` und 2 Luft):
  - Neutral: Weiß #FFFFFF, Hellgrau #D1D1D6, Grau #8D8D95, Dunkelgrau #5C5C64, Fast-Schwarz #1C1C1F
  - Akzente: Terrakotta #B5654A, Ocker #C49A3C, Oliv #7D8A55, Taubenblau #4F6D8F, Pflaume #7A5C7E, Rosé #C98C8C
  - dazu die sechs Notizfarben; „keine“ ist ein Feld mit Diagonale in `text-3`. Jede andere Farbe als Hex-Wert.
- **Rahmen-Stile:** durchgezogen; gestrichelt (Strich 4 × Stärke, Lücke 3 × Stärke, mindestens 3); gepunktet (runde Punkte, Abstand 2 × Stärke, mindestens 3). Rahmen gibt es für alle Elemente; Bilder, Text und Notizen haben standardmäßig keinen.
- **Schatten** (an/aus): wie bei Notizen, drei Stufen ohne Weichzeichner (1, 3, 6 nach unten mit Schwarz 3 %, 2,4 %, 1,6 %). Notizen haben ihn standardmäßig an.
- **Deckkraft:** 0 bis 100 % für das ganze Element.
- **Text-Einstellungen:** Zeilenabstand als Faktor (Standard 1,6 wie `fliesstext`), Zeichenabstand in Punkten (Standard 0), Ausrichtung links, mittig, rechts, Blocksatz; vertikal oben, mittig, unten. Innenabstand Text 0, Notiz 16.
- **Gruppen** (⌘G, aufheben mit ⇧⌘G) sind unsichtbar. Ausgewählt zeigen sie den Auswahl-Rahmen um ihren gemeinsamen Umriss mit allen Griffen; der Rahmen bleibt ungedreht und wächst mit, wenn sich ein Teil darin bewegt. Ein Klick wählt die ganze Gruppe, ein Doppelklick geht hinein und wählt das Teil (weitere Doppelklicks wie gewohnt, z. B. Text bearbeiten); Escape oder ein Klick daneben verlässt sie. Das Einstellungs-Panel heißt dann „Gruppe“ und stellt den Stil aller Teile auf einmal ein.
- **Benannte Stile:** Abschnitt „Stil“ oben im Einstellungs-Panel: „Ohne Stil“ und je Stil ein Knopf (aktiver als Aktiv-Karte, Projekt-Stile mit „(Projekt)“). Bei Abweichungen ein Hinweis in `beschriftung`/`text-2` und die Knöpfe „Zurücksetzen“ und „In Stil übernehmen“ nebeneinander. Darunter „+ Als Stil speichern …“ und ein Papierkorb-Knopf. Der Dialog fragt Name und „Gilt für“ (Projekt/Alle).
- **Ebenen:** Ohne Auswahl heißt das Einstellungs-Panel „Board“ und zeigt den Abschnitt „Ebenen“: je Zeile Griff zum Ziehen (`text-3`, 14), Auge und Schloss als Symbol-Knöpfe, der Name als Knopf (gewählte Ebene als Aktiv-Karte), oberste Ebene oben, 4 Abstand. Darunter Name und Deckkraft der gewählten Ebene als Panel-Zeilen, dann „+ Neue Ebene“ und ein Papierkorb-Knopf. Mit Auswahl ab zwei Ebenen der Abschnitt „Ebene“ als Liste von Knöpfen (Ebenen-Symbol, aktive als Aktiv-Karte).
- **Gesperrte Elemente** lassen sich auswählen, aber nicht verschieben, drehen, in der Größe ändern, bearbeiten oder löschen. Die Auswahl zeigt dann nur den Rahmen, keine Griffe.
- **Einstellungs-Panel (Inhalt):** einklappbare Abschnitte mit Kopf 32 hoch (Oberfläche aktiv, Chevron 14 in `text-3`), getrennt durch Haarlinien, seitlich 16 Innenabstand. Zeilen 28 hoch mit 8 Abstand; Bezeichnung links in Oberfläche `text-2`, 84 breit. Zahlenfelder und Hex-Felder wie Eingabefelder (`hover`, Radius `r-s`), Zahlen rechtsbündig, Einheit in `text-3`; ↑/↓ ändern um 1 (mit ⇧ um 10). Auswahlgruppen (Ausrichtung, Rahmen-Stil) als Knopfreihe mit Aktiv-Karte. Unterschiedliche Werte in einer Mehrfachauswahl: Platzhalter „gemischt“ in `text-3`. Ohne Auswahl ein Hinweis in `text-3`. Ganz unten der Knopf „Als Standard festlegen“.

---

## 10. Icons

- **Lucide** (freie ISC-Lizenz) als Grundlage, Linienstärke 1,6.
- Größen: 16 in Leisten und Listen, 18 in der Werkzeugpalette.
- Farbe `text-2`, aktiv `text-1`.
- Fehlende Icons werden im selben Raster und mit derselben Linienstärke selbst gezeichnet.

---

## 11. Bewegung

| Was | Dauer | Kurve |
|---|---|---|
| Hover, Farbwechsel | 120 ms | ausklingend |
| Knopf drücken | 90 ms | ausklingend, Skalierung 0,98 |
| Panel oder Menü öffnen | 200 ms | ausklingend, 6 hochgleiten, Skalierung 0,98 → 1 |
| Panel oder Menü schließen | 150 ms | nur ausblenden |
| Dialog öffnen | 240 ms | leichtes Überschwingen, cubic-bezier(0.2, 0.9, 0.3, 1.1) |
| Seitenleiste ein- oder ausklappen | 300 ms | cubic-bezier(0.2, 0.9, 0.3, 1) |
| Wechsel zwischen Seiten-Tabs | 180 ms | Überblenden |
| Umsortieren per Ziehen | direkt; andere Einträge 200 ms, Ablegen 150 ms | ausklingend; der gezogene Eintrag folgt dem Zeiger, angehoben (Skalierung 1,02, Schatten schwebend, Fläche `karte`), sein Platz bleibt frei |
| Board verschieben und zoomen | direkt | Schwung physikalisch nachlaufend: Reibung 0,000043 pro Sekunde (0,99 pro ms, Apples schnelles Abbremsen für Zeichenflächen, wie Freeform), unter 40 pro Sekunde kein Nachlauf, nach dem Zoomen kein Nachlauf, Auflegen der Finger stoppt sofort; Zoom per Tastatur 200 ms |

Ist die Systemeinstellung „Bewegung reduzieren“ aktiv, wird nur noch überblendet, höchstens 120 ms.

---

## 12. Plattformen

- **Mac:** Ampel-Knöpfe in der Seitenleiste. Der native Menübalken bleibt unverändert. Trackpad-Gesten wie in Freeform.
- **Windows:** eigene Fensterknöpfe in der Topbar (Abschnitt 2). Strg statt ⌘ in allen Kürzeln.
- **iPhone:**
  - Dieselben Farben, Materialien und Schriften.
  - Tab-Leiste unten aus Glas mit Heute, Projekte, Eingang und Suche.
  - Panels werden zu Sheets von unten (Glas stark, oben Radius 20).
  - Listenzeilen 44 hoch statt 30, damit sie sich mit dem Finger treffen lassen (Apples Mindestmaß). Menüs öffnen mit langem Drücken statt Rechtsklick.
  - Schriftgrößen folgen der Systemeinstellung für Textgröße.

---

## 13. Barrierefreiheit

- `text-1` und `text-2` erreichen auf `rahmen`, `flaeche` und `karte` mindestens Kontrast 4,5 : 1. `text-3` erreicht das nicht und ist deshalb nur für Nebensächliches erlaubt.
- Text auf Glas muss auch über dunklen Bildern lesbar bleiben. Das wird im Prototyp geprüft. Notfalls wird die Glas-Füllung erhöht.
- Alles ist per Tastatur erreichbar und hat einen sichtbaren Fokus (Abschnitt 8).
- Die Systemeinstellungen „Transparenz reduzieren“ und „Bewegung reduzieren“ werden respektiert (Abschnitte 4 und 11).

---

## 13a. App-Symbol

Festgelegt am 02.12.2026: **Karten** – zwei weiße Blätter wie auf dem Board, vorne eine Seite mit Projekt-Punkt in `ton` und drei Textzeilen, auf hellgrauem Verlauf (#F4F4F6 → #E4E4E8).
- Mac und Windows: Kachel mit Superellipse-Ecken (Radius 185 auf 1024) und weichem Schatten im macOS-Raster (824 in 1024).
- iPhone: randlos und ohne Transparenz, iOS rundet selbst ab.
- Erzeugt mit `ERRY_SYMBOL=1 flutter test test/symbol_entwuerfe_test.dart` (app/), dann in die Größen skaliert.

---

## 14. Offene Punkte

- Dunkelmodus visuell prüfen: die Materialstudie um eine dunkle Fassung von D erweitern
- Leistung von Glas über einem bewegten Board im Prototyp messen (Phase 0)
