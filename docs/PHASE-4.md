# Erry – Plan für Phase 4: Board v2

**Stand:** 13.12.2026
**Status:** Freigegeben am 13.12.2026
**Grundlage:** [KONZEPT.md](KONZEPT.md) (Abschnitte 5, 6 und 11), [STIL.md](STIL.md)

## Ziel

Das Board wird vom Sammel- zum Arbeitswerkzeug: Plakate und Abgaben direkt in Erry layouten und als druckfertiges PDF ausgeben, sauber ausrichten, Varianten auf Ebenen ein- und ausblenden, Skizzen und Pfeile ergänzen. Am Ende gestaltest du eine echte Uni-Abgabe (z. B. ein A1-Plakat) komplett in Erry und druckst sie.

**Drin:**
- **Hilfslinien und Einrasten:** Elemente rasten beim Ziehen an Kanten und Mitten anderer Elemente ein, Abstände werden angezeigt; Ausrichten und gleichmäßig Verteilen
- **Rahmen in Papierformaten** (A4 bis A0, hoch und quer) und **Export** als PDF in Druckqualität sowie PNG/JPG
- **Gruppen** (⌘G): mehrere Elemente als eins bewegen
- **Ebenen pro Board:** benannt, sichtbar, gesperrt, eigene Deckkraft
- **Benannte Stile** wie „Überschrift“ oder „Beschriftung“
- **Pfeile und Verbinder:** Linien mit Pfeilspitzen; Verbinder hängen an zwei Elementen und wandern mit
- **Freihand:** Stift-Werkzeug für Skizzen mit Maus oder Trackpad

**Bewusst noch nicht drin:** Maßstab einstellen und messen (Phase 5), iPad und Pencil (KONZEPT.md, 14), Bearbeiten dieser neuen Dinge auf dem iPhone (dort nur ansehen), Vektor-Bearbeitung von Freihand-Strichen (nur löschen, verschieben, Farbe und Stärke).

## So sieht es aus

**Einrasten beim Ziehen** (rote Hilfslinien, nur solange du ziehst):

```
        ┊
  ┌─────┊─────┐      ┌───────────┐
  │  A  ┊     │      │     B     │
  └─────┊─────┘      └───────────┘
        ┊   ◂── 24 ──▸
  ┌─────┊─────┐
  │  C (wird gezogen)│   ← rastet an der Mitte von A ein,
  └─────┊─────┘          Abstand zu B wie zwischen A und B
```

**Rahmen in Papierformat mit Export:**

```
  A1 hoch · Plakat Entwerfen 3              ⤓ PDF
  ┌───────────────────────────────────────────┐
  │  LOBBY HOTEL                              │
  │  ┌──────────┐ ┌──────────┐                │
  │  │  Foto    │ │ Grundriss│  Text …        │
  │  └──────────┘ └──────────┘                │
  │                                           │
  └───────────────────────────────────────────┘
   Alles, was im Rahmen liegt, gehört zu ihm und wandert mit.
   Mehrere Rahmen = mehrseitiges PDF (Reihenfolge wie in der Liste).
```

**Ebenen** (eigener Abschnitt „Ebenen“ im Einstellungs-Panel, solange nichts ausgewählt ist):

```
  Ebenen                         +
  ─────────────────────────────────
  👁 🔒  Grundriss            100 %
  👁     Möblierung Variante A
  ◌      Möblierung Variante B      ← ausgeblendet
  👁     Beschriftung
```

**Werkzeugpalette** (unten, bekommt Pfeil, Stift und Rahmen):

```
  ( ↖ │ T  ▢ │ ▭  ◯  ─  → │ ✎ │ ⬚ │ 🖼  ☁ │ 39 % )
     Auswahl Text Notiz Formen Pfeil Stift Rahmen Bild Drive
```

## Ablauf

```
1 Hilfslinien, Einrasten, Ausrichten und Verteilen
2 Gruppen
3 Rahmen in Papierformaten
4 PDF-Export
5 Ebenen
6 Benannte Stile
7 Pfeile und Verbinder
8 Freihand
9 Stresstest, Windows, Alltagstest
```

Die Reihenfolge folgt dem Nutzen für Abgaben: Ausrichten und Rahmen mit Export zuerst, dann Ordnung (Ebenen, Stile), zuletzt neue Zeichen-Werkzeuge. Gruppen kommen vor die Rahmen, weil beide dieselbe Grundlage brauchen („gehört zu“).

### Schritt 1: Hilfslinien, Einrasten, Ausrichten und Verteilen

- Beim Verschieben und Größe-Ändern rasten Kanten und Mitten an sichtbaren Nachbarn ein (Abstand ein paar Punkte auf dem Bildschirm, unabhängig vom Zoom). Hilfslinien in einer Signalfarbe, nur während des Ziehens.
- Gleiche Abstände: Liegt ein Element zwischen zweien, rastet es bei gleichem Abstand ein; Abstands-Chips zeigen die Zahl.
- ⌘ gedrückt halten schaltet das Einrasten beim Ziehen kurz aus.
- Ausrichten (links, Mitte, rechts, oben, Mitte, unten) und gleichmäßig verteilen (waagrecht, senkrecht) im Einstellungs-Panel, ab zwei ausgewählten Elementen.

**Fertig, wenn:** du ein Raster aus sechs Bildern ohne Zahlen eintippen sauber ausgerichtet hast.

### Schritt 2: Gruppen

- ⌘G gruppiert die Auswahl, ⇧⌘G löst die Gruppe. Klick wählt die ganze Gruppe, Doppelklick geht hinein und wählt ein einzelnes Element.
- Gruppen lassen sich verschieben, skalieren, drehen und sperren wie ein Element.
- Technisch: ein unsichtbares Element „Gruppe“ und das Feld „gehört zu“ an jedem Element (KONZEPT.md, 5). Schema-Änderung mit geprüfter Migration.

**Fertig, wenn:** du eine beschriftete Bildreihe als Gruppe verschiebst und wieder auflöst, auch mit ⌘Z.

### Schritt 3: Rahmen in Papierformaten

- Werkzeug „Rahmen“: Aufziehen oder Format wählen (A4, A3, A2, A1, A0, hoch oder quer, dazu „frei“). Weiße Fläche mit Namen darüber.
- Was du in einen Rahmen legst, gehört zu ihm: Es wandert mit und wird an seinen Kanten abgeschnitten. Herausziehen löst es wieder.
- Im Einstellungs-Panel: Format, Ausrichtung, Hintergrundfarbe, Name.
- Bei großen Formaten ist der Rahmen in Board-Punkten so groß wie das Papier in Druckpunkten (A1 = 1684 × 2384), damit Schriftgrößen im Druck stimmen.

**Fertig, wenn:** ein A1-Plakat mit Bildern, Text und einem PDF-Plan im Rahmen liegt und mitwandert.

### Schritt 4: PDF-Export

- Rechtsklick auf einen Rahmen oder Knopf „PDF“ über dem Rahmen: Export dieses Rahmens. Im Menü „Ablage“: alle Rahmen des Boards als ein mehrseitiges PDF.
- **Text und Formen als Vektoren** (scharf in jeder Größe, durchsuchbar), **Bilder in Originalauflösung** eingebettet, **PDF-Pläne** in hoher Auflösung gerastert (300 dpi). Schriften werden eingebettet.
- Außerdem **PNG oder JPG** pro Rahmen (Auflösung wählbar, z. B. für Präsentationen oder Instagram).
- Speichern über den normalen Sichern-Dialog; danach „Im Finder zeigen“.
- Dafür kommt das Paket `pdf` (frei, Apache-Lizenz) dazu. Es schreibt PDFs in reinem Dart, also gleich auf Mac und Windows.

**Fertig, wenn:** dein A1-Plakat als PDF in Vorschau/Acrobat genauso aussieht wie in Erry und der Copyshop es drucken kann.

### Schritt 5: Ebenen

- Jedes Board hat mindestens eine Ebene. Neue Elemente landen in der gerade gewählten Ebene.
- Ebenen-Liste im Einstellungs-Panel (wenn nichts ausgewählt ist): umbenennen, per Ziehen umsortieren, ein-/ausblenden, sperren, Deckkraft.
- Bei einer Auswahl zeigt der Abschnitt „Ebene“ im Panel, wo sie liegt, und verschiebt sie in eine andere Ebene.
- Gesperrte Ebenen lassen sich nicht anklicken (gut für einen Grundriss als Unterlage). Ausgeblendete Ebenen fehlen auch im PDF-Export.
- Schema-Änderung: Tabelle „Ebenen“, Feld „Ebene“ am Element, synchronisiert wie alles andere.

**Fertig, wenn:** du zwei Möblierungsvarianten über einem gesperrten Grundriss umschaltest.

### Schritt 6: Benannte Stile

- „Als Stil speichern …“ im Einstellungs-Panel nimmt die Werte des gewählten Elements (z. B. Schrift, Größe, Farbe) unter einem Namen auf.
- Stil-Auswahl oben im Panel; ein geänderter Stil ändert alle Elemente, die ihn nutzen. Einzelne Werte lassen sich weiter abweichend setzen (sichtbar markiert, „auf Stil zurücksetzen“).
- Stile gelten pro Projekt oder für die ganze App, wie die Board-Standards.

**Fertig, wenn:** du die Größe aller Bildunterschriften eines Plakats mit einer Änderung anpasst.

### Schritt 7: Pfeile und Verbinder

- Linien bekommen Enden: keins, Pfeil, Punkt, Strich (je Ende einstellbar). Werkzeug „Pfeil“ legt direkt eine Linie mit Pfeilspitze an.
- **Verbinder:** Ziehst du ein Linienende auf ein Element, hängt es dort an (Kante oder Mitte) und wandert mit, wenn du das Element verschiebst. Gerade oder rechtwinklig geknickt.

**Fertig, wenn:** ein kleines Ablauf-Diagramm beim Umsortieren der Kästen zusammenhängt.

### Schritt 8: Freihand

- Werkzeug „Stift“: zeichnen mit Maus oder Trackpad, Striche werden geglättet. Farbe, Stärke, Deckkraft (für Textmarker-Effekt).
- Ein Strich ist ein Element: auswählen, verschieben, skalieren, löschen.
- Radierer: Klick auf einen Strich löscht ihn ganz (kein Teil-Radieren).

**Fertig, wenn:** du einen Grundriss-Ausschnitt mit Skizzen und Markierungen kommentiert hast.

### Schritt 9: Stresstest, Windows, Alltagstest

- Stress-Board um Rahmen, Ebenen, Gruppen, 300 Freihand-Striche und 100 Verbinder erweitern; die Grenzen aus Phase 0 müssen halten.
- PDF-Export des Stress-Boards (A0) mit Zeit- und Speicher-Messung.
- Windows-Build über GitHub, alle Schritte am PC.

**Fertig, wenn:** du eine echte Abgabe in Erry gestaltet, exportiert und gedruckt hast.

## Was du in Phase 4 tun musst

- Für Schritt 4 eine echte Abgabe oder ein Plakat als Testfall, idealerweise einmal wirklich drucken
- Nebenher: die offenen Tests aus Phase 3 und der Feedback-Runde 1 (PHASE-3.md)

## Entschieden (13.12.2026)

1. **Reihenfolge** wie oben: Ausrichten → Gruppen → Rahmen → PDF-Export → Ebenen → Stile → Pfeile → Freihand.
2. **Ebenen-Liste** im Einstellungs-Panel, solange nichts ausgewählt ist.
3. **Rahmen schneiden ab**, was über den Rand ragt (wie Freeform und Figma).
4. **Export** als PDF und zusätzlich als PNG/JPG (pro Rahmen ein Bild).

## Ergebnisse

| Schritt | Ergebnis | Datum |
|---|---|---|
| 1 Einrasten, Anordnen | Beim Verschieben rasten Kanten und Mitten der Auswahl (gemeinsamer Umriss) an den sichtbaren Nachbarn ein, Fangbereich 6 Bildschirmpunkte; liegt sie zwischen zwei Nachbarn, rastet sie bei gleichen Abständen ein und zeigt beide Maße als Chips. Beim Größe ändern rastet die gezogene Kante ein (nicht bei gedrehten Elementen). Hilfslinien über alle bündigen Elemente, nur während des Ziehens. ⌘ (Windows: Strg) hält das Einrasten an. Panel-Abschnitt „Anordnen“ ab zwei Elementen: sechs Ausrichtungen, ab drei zwei Verteilungen, gesperrtes bleibt liegen, ein ⌘Z-Schritt. Kein Eintrag im Kontextmenü (es hat keine Untermenüs, acht Einträge wären zu viel). Tests: Kante, Fangbereich, gleiche Abstände, Ausrichten, Verteilen, Ziehen mit und ohne ⌘ | 13.12.2026 |
| 2 Gruppen | Schema 10 mit geprüfter Migration: Element bekommt „gehört zu“, Ebene und benannten Stil (die beiden letzten schon für Schritt 5 und 6, damit es nur eine Migration gibt). Gruppe = unsichtbares Element, ihr Rechteck ist immer der Umriss ihrer Teile (bleibt ungedreht). ⌘G und ⇧⌘G, dazu im Kontextmenü; verschachtelt möglich. Klick wählt die äußerste Gruppe, Doppelklick geht eine Stufe hinein, Escape heraus. Verschieben, Größe, Drehen (Teile drehen um die Gruppenmitte), Sperren, Ausrichten, Kopieren, Duplizieren und Löschen nehmen den Inhalt mit; Kopien bekommen eigene Gruppen. Auflösen legt nur die Gruppe in den Papierkorb, alles ein ⌘Z-Schritt. Tests: Gruppieren, Klick/Lasso, Verschieben mit Rückgängig, Ziehen und Drehen, verschachtelt, Duplizieren, Auflösen, Ausrichten | 13.12.2026 |
| 3 Rahmen | Neue Elementart „Rahmen“ (Name im Inhalt, kein neues Schema nötig). Werkzeug F: Klick A4 hoch, Ziehen frei; liegt unter allem und nimmt auf, was mit der Mitte darin liegt. Format ergibt sich aus der Größe (A4–A0 in Druckpunkten, sonst frei), Panel mit Name, Format, Ausrichtung und Hintergrund. Inhalt (auch Gruppen) wird abgeschnitten und direkt über seinem Rahmen gezeichnet; verschieben nimmt ihn mit, Größe ändern nicht; hinein- und herausziehen, Einfügen, Duplizieren und neue Bilder/PDFs ordnen per Mitte zu. Rahmen drehen sich nicht und liegen nicht in anderen Rahmen. Ein Klick auf freie Rahmenfläche wählt den Rahmen (Lasso also außerhalb beginnen). Nebenbei: Knopfreihen im Panel nutzen die volle Breite. Tests: Aufnehmen, Reihenfolge, Treffer, Verschieben, Größe, Hinein/Heraus, Kopien | 13.12.2026 |
| 4 Export | Rechtsklick auf einen Rahmen: „Als PDF exportieren …“ und „Als Bild exportieren …“ (PNG oder JPG, 72/150/300 dpi, Pixelgröße wird angezeigt); Rechtsklick aufs freie Board: alle Rahmen als ein mehrseitiges PDF. Seite = Rahmen, 1 Board-Punkt = 1 Druckpunkt, Hintergrund als Vektorfläche. **Abweichung vom Plan:** Text und Formen sind nicht als Vektoren drin, sondern einzeln mit 300 dpi gerastert, weil Errys Schriften variabel sind und das Paket `pdf` sie nur in einem Gewicht einbetten kann (fette Überschriften wären dünn geworden). Damit das PDF trotzdem durchsuchbar ist, liegt der Text unsichtbar darüber. Schlichte Bilder (JPEG/PNG, ungedreht, ohne Rahmen, Schatten, Ecken) kommen in Originalauflösung hinein, PDF-Pläne mit 300 dpi; sehr große Elemente werden auf 48 Megapixel begrenzt. Speichern über den Sichern-Dialog, danach „Im Finder zeigen“ (dafür darf Erry jetzt vom Nutzer gewählte Dateien schreiben). Kein Knopf über dem Rahmen und kein Eintrag im Menü „Ablage“: der Rechtsklick reicht. Neue Pakete `pdf` und `image`. Test: PDF und PNG eines Rahmens mit Text, Foto, Notiz und Ellipse | 13.12.2026 |
| 5 Ebenen | Ebenen sind unsichtbare Board-Elemente der Art „Ebene“ (Name, Reihenfolge, sichtbar, gesperrt, Deckkraft im Stil) statt einer eigenen Tabelle: so laufen Sync, ⌘Z und Papierkorb ohne neues Schema mit; das Feld „Ebene“ am Element kam schon mit Schema 10. Jedes Board hat die Grundebene „Ebene 1“ (feste Kennung, entsteht erst beim ersten Ändern; Elemente ohne Ebene liegen in ihr). Ohne Auswahl zeigt das Panel „Board“ mit der Ebenen-Liste (oberste oben): ziehen zum Umsortieren, Auge, Schloss, Klick wählt die Ebene für neue Elemente, darunter Name, Deckkraft, „Neue Ebene“ und Löschen (Elemente rutschen eine Ebene nach unten; die Grundebene bleibt). Mit Auswahl ab zwei Ebenen der Abschnitt „Ebene“ zum Umlegen. Ausgeblendete Ebenen fehlen in Zeichnung, Treffern, Einrasten und Export; gesperrte sind zu sehen, aber nicht anklickbar. Tests: Grundebene, Reihenfolge, Sperren, Ausblenden, Sortieren, Umlegen, Löschen | 13.12.2026 |
| 6 Benannte Stile | Eigene Tabelle „Stile“ (Schema 11, im Sync als „stil“; Name, Projekt oder ganze App, Werte). Abschnitt „Stil“ im Panel: „Ohne Stil“, die Stile von Projekt und App, „Als Stil speichern …“ (Name, gilt für Projekt oder Alle) und Löschen (Papierkorb; Elemente behalten ihr Aussehen). Elemente verweisen über `stilId` darauf; ihre eigenen Werte gelten als Abweichung. Abweichungen werden gezählt und lassen sich zurücksetzen oder in den Stil übernehmen; dann ändern sich alle Elemente mit diesem Stil. Stil entfernen behält das Aussehen als eigene Werte. Tests: Zuweisen, Stil ändern, Abweichung, Zurücksetzen, Entfernen; Migration 10→11 | 13.12.2026 |
| 7 Pfeile und Verbinder | Linien haben je Ende keins, Pfeil, Punkt oder Strich und den Verlauf gerade oder rechtwinklig (Abschnitt „Enden“ im Panel). Werkzeug „Pfeil“ (Taste P) legt eine Linie mit Pfeilspitze an. Ein Linienende, das auf einem Element losgelassen wird (beim Anlegen oder beim Ziehen eines Endpunkts), hängt dort an: an der Mitte (Linie endet an der Kante zum anderen Ende) oder, wenn nah daran, an einer Kantenmitte; ein Rahmen zeigt das Ziel. Die Szene rechnet die Lage verbundener Enden bei jedem Stand neu, der Verbinder wandert also auch live beim Ziehen und auf anderen Geräten mit, ohne dass die Linie umgeschrieben wird; fehlt das Element, bleibt die gespeicherte Lage. Duplizieren hängt Kopien an die Kopien. Kein neues Schema (Angaben im Stil der Linie). Tests: Anker, Mitwandern, Knick, Treffer auf dem Knick, Andocken/Lösen, Kopien | 13.12.2026 |
| 8 Freihand | Neue Element-Art „Freihand“ (kein neues Schema: die Art steht als Text in der Element-Tabelle). Punkte stehen im Stil relativ zum Rechteck, so geht der Strich beim Skalieren mit und landet nicht im Suchindex. Werkzeug „Stift“ (Taste S) zeigt den Strich beim Zeichnen gleich in Farbe und Stärke, vereinfacht ihn beim Loslassen (höchstens 0,75 px Abweichung) und zeichnet ihn als weiche Kurve; der Stift bleibt danach in der Hand. Eigener Standard (Farbe, Stärke, Deckkraft) über „Als Standard festlegen“; im Panel heißt der Abschnitt bei Linien und Freihand jetzt „Strich“. „Radierer“ (Taste E) löscht ganze Striche per Klick oder Ziehen, getroffene werden bis zum Loslassen blass; ein Schritt zum Rückgängigmachen, Striche landen im Papierkorb. Auswählen, verschieben, skalieren, drehen wie jedes Element; Treffer nur auf dem Strich. Tests: Vereinfachen, Skalieren, Treffer, gerade Striche und Tupfer, Punktliste in der Datenbank | 13.12.2026 |
| 9 Stresstest, Windows, Abschluss | Am Mac fertig. Stress-Board erweitert (`app/stresstest`): 3 Ebenen (eine mit 80 % Deckkraft, also eigener Zeichenschicht), ein A0- und neun A1-Rahmen mit Inhalt, 50 Gruppen, 300 Freihand-Striche, 100 Verbinder (die Hälfte rechtwinklig), zusammen 1660 Elemente. Messung siehe unten: alles weit im Budget. CI war seit der 1,15-Vergrößerung rot, weil die mitgelieferte Fremd-Bibliothek in `tools/fremd` einen Stil-Hinweis hatte; der Ordner ist jetzt von der Prüfung ausgenommen. Offen: Windows am PC, Alltagstest, eine echte gedruckte Abgabe | 13.12.2026 |

### Stresstest Phase 4 (Mac, 13.12.2026)

Profil-Build, 60 Hz (Budget 16,7 ms), Board-Fläche 1279 × 769. Starten im Ordner `app`: `flutter run --profile -d macos -t stresstest/stresstest.dart`.

| Messung | Ziel | Phase 2 | Phase 4 |
|---|---|---|---|
| Verschieben: Bilder im Budget | 95 % | 100 % (p95 3,7 ms) | 100 % (p95 2,9 ms, p99 5,5 ms) |
| Zoomen 5 % bis 400 %: Bilder im Budget | 95 % | 100 % (p95 2,3 ms) | 100 % (p95 2,2 ms, p99 3,7 ms, höchstens 8,6 ms) |
| Board steht | unter 1 s | 0,07 s | 0,09 s |
| PDF scharf nach Hineinzoomen | unter 0,5 s | 0,15 s | 0,13 s |
| PDF-Export A0 (36 Fotos 4000 × 3000) | – | – | 0,5 s, 80 MB (Fotos im Original eingebettet) |
| Speicher | unter 1,5 GB | 252 MB | 585 MB nach dem Export (höchstens 646 MB; der Export braucht kurz rund 360 MB) |

Ebenen mit eigener Deckkraft, Verbinder und Freihand kosten beim Zeichnen kaum etwas. Den Speicher treibt vor allem der Export, er bleibt aber weit unter der Grenze.

### Updater für Windows (13.12.2026)

Erry fragt auf Windows 20 Sekunden nach dem Start und dann alle 6 Stunden bei GitHub nach der neuesten Version (`app/lib/aktualisierung.dart`). Gibt es eine neuere, erscheint über dem Papierkorb „Update auf …“. Ein Klick lädt den Installer, prüft die Prüfsumme, die GitHub zu jeder Datei angibt, startet ihn unsichtbar und schließt Erry sauber; der Installer startet Erry danach neu. Angenommen werden nur Downloads von github.com. Neue Version veröffentlichen: Version in `app/pubspec.yaml` erhöhen, committen, dann Tag `vX.Y.Z` pushen; `release.yml` baut den Installer und legt das Release an. Builds ohne Tag (Mac, CI-Testbuild) haben keinen Updater. Tests: Versionsvergleich, Laden und Prüfen, falsche Prüfsumme, fremde Adresse.
