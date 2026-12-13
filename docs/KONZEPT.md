# Erry – Konzept

**Stand:** 13. Dezember 2026
**Status:** Phasen 0 bis 3 umgesetzt (PHASE-0.md bis PHASE-3.md). Phase 4 „Board v2“ ist am Mac gebaut (PHASE-4.md): Einrasten, Gruppen, Rahmen, Export, Ebenen, benannte Stile, Verbinder, Freihand. Offen sind Windows-Test, Alltagstest und eine echte gedruckte Abgabe.

Dieses Dokument ist die verbindliche Grundlage für Erry. Ändert sich eine Entscheidung, wird sie hier geändert und im Entscheidungsprotokoll (Abschnitt 14) vermerkt, nicht nur im Chat.

---

## 1. Worum es geht

Erry ist eine persönliche App, in der Uni (Innenarchitektur), eigene App-Projekte und Privates (zum Beispiel Gym) zusammenlaufen. Man plant, schreibt auf, sammelt und arbeitet visuell auf Boards. **Das Board ist der Kern.**

### Leitprinzipien

1. **Beim Gestalten viele Optionen, beim Organisieren wenige.** Das Board bekommt jede Einstellung. Die Ordnung drumherum ist fest vorgegeben.
2. **Produktiv statt Bastelprojekt.** Erry darf kein neues Prokrastinationshobby werden. Ein neues Konzept kommt nur dazu, wenn es im Alltag wirklich fehlt.
3. **Freeform als Grundgefühl:** ruhig, direkt, man arbeitet sofort.
4. **Arbeiten statt verwalten.** Wer in einem Board arbeitet, bleibt dort, bis er selbst zurückgeht.
5. **Local-first:** Alles funktioniert offline, der Sync läuft im Hintergrund.
6. **Keine laufenden Serverkosten.** Die Daten liegen im eigenen Google Drive.

### Bewusst nicht dabei (vorerst)

- Notion-Komplexität: Tabellen oder Datenbanken, Eigenschaften, Vorlagen, Tags, Rückverweise
- Eine eigene Sammlung pro Projekt: Gesammelt wird direkt aufs Board oder in den Text.
- Echtzeit-Zusammenarbeit mit anderen
- iPad und Apple Pencil
- Liquid Glass oder ein Nachbau der Apple-Optik
- Volles Bearbeiten von Boards auf dem iPhone

---

## 2. Plattformen

| Priorität | Plattform | Rolle |
|---|---|---|
| 1 | macOS | Hauptgerät, alle Funktionen |
| 2 | Windows | funktional dieselbe App, alle Funktionen |
| 3 | iPhone | Begleiter: Heute, Aufgaben, Text-Seiten lesen und schreiben, schnell sammeln, Boards ansehen |

Mac und Windows bekommen denselben eigenen Erry-Look. Wie er aussieht, legt [STIL.md](STIL.md) fest. Erry ist eine echte, installierte App, keine Website.

---

## 3. Tech-Stack

**Entscheidung: Flutter**, also eine Codebasis für Mac, Windows und iPhone. Endgültig bestätigt am 01.12.2026 nach Phase 0.

Gründe:
- Windows ist gleichwertig. Für eine Person ist eine einzige Codebasis die einzige auf Dauer wartbare Lösung.
- Das Board wird selbst gezeichnet, und genau dafür hat Flutter eine eigene Rendering-Engine.
- Mit einem eigenen Look entfällt der Nachteil, die Apple-Optik nachbauen zu müssen.

Verworfen:
- **Nativ (Swift plus eigene Windows-App):** Board, Sync und Editor müssten doppelt gebaut werden, und Windows würde dauerhaft hinterherhinken.
- **Web-Technik in einer App-Hülle (Tauri, Electron):** fühlt sich wie eine Website an, und auf dem iPhone sind die Speichergrenzen bei vielen Bildern zu eng.
- **React Native, Compose Multiplatform, .NET MAUI:** auf Mac oder Windows unreif, oder das Mac-Gefühl ist schlechter.

Apple-spezifische Funktionen kommen in kleine Swift-Module:
- Apple Kalender (EventKit)
- Teilen-Menü auf dem iPhone (Share Extension)
- Quick-Look-Vorschauen
- nativer Menübalken
- später Widgets

### Code-Aufbau

Ein Repository mit mehreren Paketen:

| Paket | Inhalt |
|---|---|
| `erry_core` | Modelle und Regeln, reines Dart ohne Oberfläche |
| `erry_data` | lokale Datenbank, Zugriffsschicht, Sync, Dateispeicher |
| `erry_board` | Board-Engine (Szene, Geometrie, Werkzeuge, Undo, Rendering) mit eigener Spielwiesen-App zum isolierten Testen |
| `erry_drive` | Google-Drive-Anbindung |
| `erry_ui` | Design-System: Farben, Schrift, Komponenten, Plattform-Details wie Tastenkürzel |
| `app` | die App selbst: Navigation, Heute, Projekte, Seiten |

**Umgebung (30.11.2026):** Xcode 27.2 ist installiert, Flutter noch nicht. Windows-Versionen lassen sich nur auf Windows bauen, entweder mit Flutter auf dem eigenen PC oder automatisch über GitHub Actions.

---

## 4. Aufbau der App

Für dich als Nutzer gibt es nur diese Begriffe: **Heute, Eingang, Suche, Bereich, Projekt, Seite (Board oder Text), Aufgabe, Termin.**

### Seitenleiste

Oben stehen Heute, Eingang und Suche, darunter die Bereiche mit ihren Projekten.
- **Bereiche** sind nur Gruppen (zum Beispiel Uni, Apps, Leben) ohne eigenen Inhalt.
- Das Symbol am Projekt zeigt, ob es mit einem Board oder mit Text startet.
- Die Seitenleiste lässt sich ganz einklappen.

### Projekt = Übersicht + Seiten

Jede Seite ist entweder ein **Board** oder ein **Text**.

**Die Übersicht** ist die Startseite des Projekts und bewusst leicht gehalten:

```
┌─ Entwerfen 3 ────────────────────────────── Abgabe 18. Jan ─┐
│                                                             │
│  ┌────────────┐  ┌────────────┐      Aufgaben         4/9   │
│  │            │  │            │      [ ] Grundriss 1:50 Fr  │
│  │ Moodboard  │  │ Grundriss  │      [ ] Collage        Mo  │
│  └────────────┘  └────────────┘      + Aufgabe              │
│  ┌────────────┐  ┌ ─ ─ ─ ─ ─ ─┐                             │
│  │            │  │  + Board   │      Termine                │
│  │ Recherche  │  │  oder Text │      Di 10:00 Korrektur     │
│  └────────────┘  └ ─ ─ ─ ─ ─ ─┘      Do 14:00 Werkstatt     │
└─────────────────────────────────────────────────────────────┘
```

- Hauptinhalt sind die Seiten als große Vorschaubilder.
- Daneben steht eine schmale Spalte mit den Aufgaben samt Fortschritt und den nächsten Terminen.
- Mehr gibt es dort nicht.

**Der Arbeitsmodus** beginnt, sobald du eine Seite öffnest. Die Seite füllt dann das Fenster:

```
┌─────────────────────────────────────────────────────────────┐
│ ‹ Entwerfen 3  Moodboard · Grundriss · +   [4/9] [Di 10:00] │
├─────────────────────────────────────────────────────────────┤
│   ┌─────────┐ ┌─────┐                                       │
│   │  Bild   │ │Bild │      Lichtkonzept: warm, indirekt     │
│   └─────────┘ │     │                                       │
│               └─────┘      ┌──────────────┐                 │
│                            │ Haftnotiz    │                 │
│                            └──────────────┘                 │
│                                                             │
│          ( Auswahl · Text · Notiz · Form · Bild · Stift )   │
└─────────────────────────────────────────────────────────────┘
```

- Die Seiten erscheinen als schlanke Tabs neben dem Projektnamen, aber erst ab zwei Seiten.
- Die Knöpfe „4/9“ (Aufgaben) und „Di 10:00“ (nächster Termin) öffnen ein schwebendes Panel. Ein Klick daneben schließt es wieder.
- Das Einstellungs-Panel des Boards lässt sich über einen eigenen Knopf ein- und ausblenden.

### Ablauf

1. **Neues Projekt:** Es öffnet sich die Übersicht. Dort legst du die erste Seite an (Board oder Text), dazu ein paar Aufgaben, die Abgabe und welche Termine zum Projekt gehören.
2. **Seite öffnen:** Du bist im Arbeitsmodus und bleibst dort.
3. **Projekt erneut öffnen** (über Seitenleiste, Heute oder Suche): Erry öffnet dort, wo du zuletzt warst. Erry merkt sich das pro Projekt und pro Gerät.
4. **Zurück zur Übersicht:** Klick auf den Projektnamen, oder ⌘↑ auf dem Mac (wie „übergeordneter Ordner“ im Finder) bzw. Alt+↑ auf Windows (wie im Explorer).

### Heute

Die einzige projektübergreifende Übersicht. Sie zeigt:
- Aufgaben, die heute fällig oder für heute geplant sind
- Termine von heute und der Woche
- Überfälliges

### Eingang

Hier landet schnell Gesammeltes, das noch keinem Projekt gehört: Fotos, Screenshots, Links, Dateien. Auf dem iPhone kommen sie über das Teilen-Menü oder die Kamera hinein. Später ziehst du sie aufs Board oder in einen Text.

### Suche

Sie durchsucht Projektnamen, Text-Seiten, Texte auf Boards, Aufgaben und Dateinamen.

---

## 5. Datenmodell

```
Bereich ─ Projekt ─┬─ Seite (Board) ─ Ebene ─ Element ──→ Datei
                   ├─ Seite (Text) ───────────────────────→ Datei
                   ├─ Aufgabe ─ Unteraufgabe (beliebig tief)
                   └─ Kalender-Regel (die Termine selbst bleiben im Apple Kalender)
Eingangsobjekt ──→ Datei | Link
Board-Standard und Stil (für die ganze App, pro Projekt überschreibbar)
```

Jedes Objekt hat eine ID (UUID) sowie die Zeitpunkte für Erstellen und Ändern. Gelöscht wird nichts sofort: Gelöschtes kommt zuerst in einen Papierkorb.

| Objekt | Wichtige Felder |
|---|---|
| Bereich | Name, Reihenfolge |
| Projekt | Bereich, Name, Farbe, Symbol, Abgabe- oder Zieldatum (optional), Reihenfolge |
| Seite | Projekt, Art (Board oder Text), Titel, Reihenfolge, Vorschaubild |
| Text-Inhalt | Dokument in eigenem, editorunabhängigem Format: Absätze, Überschriften, Listen, Checkboxen, Bilder, Link-Karten, Dateien |
| Ebene | Seite, Name, sichtbar, gesperrt, Deckkraft, Reihenfolge |
| Element | Seite, Ebene, Typ, übergeordnete Gruppe oder Rahmen, Position, Größe, Drehung, Reihenfolge, Stil, Inhalt, gesperrt |
| Datei | Inhalts-Hash, Typ, Größe, Maße, Seitenzahl (bei PDF), Vorschaustufen, Herkunft (Import, Web-Link, Drive-Verknüpfung) |
| Aufgabe | Projekt, übergeordnete Aufgabe, Titel, Notiz, fällig am, geplant für, erledigt, Reihenfolge |
| Kalender-Regel | Projekt, Kalender und/oder Titel-Stichwort, von Hand zugeordnete Termine |
| Eingangsobjekt | Datei oder Link, kurze Notiz |
| Board-Standard | Elementtyp, Geltung (ganze App oder ein Projekt), Stilwerte |
| Stil | Name, Elementtyp, Stilwerte |

**Elementtypen:** Bild, PDF-Seite, Text, Haftnotiz, Form, Linie oder Pfeil, Verbinder, Freihand-Strich, Link-Karte, Datei-Karte (jedes Format, mit Standard-Vorschau), Rahmen, Gruppe.

**Fortschritt:** Bei einer Aufgabe ist das der Anteil erledigter Unteraufgaben, im Projekt der Anteil erledigter Aufgaben.

**Nur lokal, nicht synchronisiert:** der letzte Ort pro Projekt, die Ansichtsposition pro Seite, die Fensteraufteilung, Zwischenspeicher und die Kalender-Berechtigung.

**Reihenfolgen** werden als „fraktionaler Index“ gespeichert. Damit kann man ein Element zwischen zwei andere schieben, ohne alle anderen umzunummerieren, und es entstehen keine Sync-Konflikte.

---

## 6. Board

### Funktionen

Grundgefühl ist Freeform. Ergänzt wird, was dort fehlt:

- **Einstellungs-Panel rechts**, ein- und ausblendbar. Es zeigt alle Eigenschaften der aktuellen Auswahl in einklappbaren Abschnitten. Bei Mehrfachauswahl steht „gemischt“, wo die Werte verschieden sind. Die Abschnitte:
  - Text: Schrift, Größe, Gewicht, Zeilen- und Zeichenabstand, Ausrichtung horizontal und vertikal, Innenabstand
  - Füllung
  - Rahmen: Stärke, Farbe, Stil, Eckenradius
  - Schatten und Deckkraft
  - Position, Größe und Drehung als Zahlen
  - Ebene und Sperren
- **Standards für neue Elemente** pro Elementtyp, für die ganze App oder pro Projekt. Ein Knopf „Als Standard festlegen“ übernimmt die aktuelle Einstellung, zum Beispiel Text linksbündig.
- **Benannte Stile** wie „Überschrift“ oder „Beschriftung“. Änderst du einen Stil, ändern sich alle Elemente, die ihn nutzen.
- **Ebenen pro Seite:** benannt, sichtbar, gesperrt, mit eigener Deckkraft. Zum Beispiel den Grundriss sperren und Möblierungsvarianten ein- oder ausblenden.
- **Mehrere Boards pro Projekt** als Seiten, schnell erreichbar über Tabs und Tastenkürzel.
- **Später:**
  - Rahmen in Papierformaten (A4 bis A0) mit PDF-Export in Druckqualität
  - Hilfslinien, Einrasten, gleichmäßig verteilen
  - Verbinder und Freihand
  - Maßstab einstellen und messen

### Technik

- **Eigene Zeichenschicht** statt eines eigenen Oberflächen-Bausteins pro Element.
- **Räumlicher Index:** Nur Sichtbares wird gezeichnet, und Klicks werden schnell dem richtigen Element zugeordnet.
- **Bilder in Detailstufen:** Je nach Zoom wird die passende Vorschaugröße geladen. Bilder werden im Hintergrund dekodiert, mit festem Speicherbudget.
- **PDFs als Kacheln**, die beim Hineinzoomen schärfer nachgerendert werden, wie bei Karten-Apps.
- **Zwei Schichten:** Der Inhalt wird zwischengespeichert. Darüber liegt eine leichte Schicht für Auswahlrahmen, Griffe und Hilfslinien.
- **Text** wird normal gezeichnet. Beim Bearbeiten liegt ein echtes Textfeld exakt darüber, damit Cursor, Markieren und Rechtschreibprüfung richtig funktionieren.
- **Ein Werkzeug-Zustandsautomat** verarbeitet alle Eingaben einheitlich: Trackpad (zwei Finger verschieben, Pinch zoomt), Maus, Touch und Tastatur.
- **Jede Änderung ist eine einzelne Operation.** Dieselbe Operation steuert Rückgängig/Wiederholen, das Speichern und den Sync. Beim Ziehen wird erst am Ende gespeichert.
- **Stress-Board als fester Maßstab:** 1000 Elemente, 300 große Fotos und ein 80-seitiger PDF-Plansatz. Ziel: flüssiges Verschieben und Zoomen bei der vollen Bildwiederholrate und ein festes Speicherlimit auf dem iPhone.
- **HEIC-Fotos** vom iPhone bekommen beim Import zusätzlich eine JPEG-Kopie, sonst kann Windows sie nicht anzeigen.

### iPhone

Auf dem iPhone kann man Boards ansehen und zoomen und einfache Dinge erledigen, etwa ein Foto hinzufügen oder etwas verschieben. Ein Einstellungs-Panel gibt es dort nicht.

---

## 7. Text-Seiten

Text-Seiten funktionieren wie Apple Notizen: Überschriften, Absätze, Listen, Checkboxen, Bilder, Link-Karten und Dateien.
- Eine Zeile lässt sich zur Aufgabe machen. Sie landet dann in den Aufgaben des Projekts.
- Der Inhalt wird in einem eigenen Format gespeichert, damit sich der Editor später austauschen lässt.

---

## 8. Aufgaben und Termine

### Aufgaben

- Jede Aufgabe gehört zu einem Projekt und kann beliebig tief Unteraufgaben haben.
- Es gibt zwei Daten: **fällig am** (die Deadline) und **geplant für** (wann du es machst).
- Anlegen kannst du Aufgaben in der Übersicht, im Aufgaben-Panel oder aus einer Textzeile.
- Sie erscheinen in „Heute“.

### Termine

Termine kommen aus dem Apple Kalender, also aus allen Diensten, die dort angebunden sind.
- **Mac und iPhone** lesen den Kalender direkt (EventKit). Neue Termine legt Erry direkt im Apple Kalender an.
- **Windows** hat keinen Zugriff auf den Apple Kalender. Mac und iPhone spiegeln deshalb die kommenden Wochen in Errys Sync, und Windows zeigt sie an, zunächst nur lesend.
- **Zuordnung zu Projekten:** per Regel (welcher Kalender, welches Stichwort im Titel) und zusätzlich von Hand. Termine, die du in Erry innerhalb eines Projekts anlegst, sind automatisch verknüpft.

---

## 9. Sync und Speicher

Es gibt keinen eigenen Server und keine laufenden Kosten. **Errys Cloud ist dein eigenes Google Drive.**

- **Lokal:** Jedes Gerät hat alle Daten in einer eigenen Datenbank (SQLite).
- **Hochladen:** Jede Änderung kommt in ein lokales Änderungsprotokoll. Das wird gebündelt als Datei in einen Erry-Ordner im Drive geladen.
- **Abholen:** Die anderen Geräte holen sich neue Einträge regelmäßig ab, nach einigen Sekunden bis etwa einer halben Minute.
- **Board-Elemente, Aufgaben und andere Datensätze:** Pro Feld gewinnt die neueste Änderung. Dafür sorgt eine Hybrid Logical Clock, eine Zeitlogik, die auch falsch gehende Geräte-Uhren abfängt.
- **Text-Seiten** werden als Ganzes gespeichert. Wurde dieselbe Seite offline auf zwei Geräten geändert, entsteht eine Konfliktkopie, statt dass etwas still überschrieben wird.
- **Gesamtstände:** Regelmäßig wird der komplette Stand gespeichert, und alte Protokolle werden aufgeräumt. Ein neues Gerät lädt den letzten Gesamtstand und danach den Rest.
- **Dateien** werden anhand ihres Inhalts erkannt, gleiche Dateien liegen also nur einmal im Speicher. Sie liegen als normale Dateien im Drive. Vorschaubilder erzeugt jedes Gerät selbst, und auf dem iPhone werden Originale nur bei Bedarf geladen.
- **Sicherheit:** Gelöschtes bleibt 30 Tage im Papierkorb. Dazu kommt regelmäßig ein Komplett-Export als Backup.
- **Vorbild:** Die Notiz-App Joplin synchronisiert nach demselben Grundprinzip über Cloud-Ordner.
- **Grenzen:**
  - kein Echtzeit-Sync, keine Zusammenarbeit mit anderen
  - Speicher: 15 GB gratis, geteilt mit Gmail und Google Fotos. Danach braucht es Google One.

---

## 10. Google Drive

- Ein einziger Google-Login (privates Konto) deckt Sync und Drive-Zugriff ab.
- **Erry-Ordner:** Erry bekommt nur Zugriff auf Dateien, die es selbst angelegt hat. Das ist eine unkritische Berechtigung.
- **Bestehende Dateien** erreichst du über einen Drive-Browser in Erry. Für jede Datei gibt es zwei Wege:
  - **Importieren:** Erry legt eine Kopie an.
  - **Verknüpfen:** Die Datei bleibt im Drive, und Erry zeigt immer die aktuelle Version. Das ist der richtige Weg für Arbeitsdateien aus anderen Programmen (DWG, SketchUp und so weiter).

  Ein Doppelklick öffnet die Datei im Standardprogramm.
- **Lesezugriff auf alle Dateien** gilt bei Google als „eingeschränkte“ Berechtigung. Für die private Nutzung läuft Erry deshalb als nicht geprüfte App im Normalbetrieb, und beim Login erscheint ein Warnhinweis. Im Testmodus von Google laufen Logins nach 7 Tagen ab. Das wird in Phase 0 geprüft.
- **Windows:** Der Login läuft über den Browser.

---

## 11. Roadmap

Jede Phase endet mit einer Version, die du im Alltag benutzt.

### Phase 0: Entscheidung und Fundament

Ausführlicher Plan mit Aufgaben, Messzielen und „Fertig, wenn …“: [PHASE-0.md](PHASE-0.md).

Noch keine Features, nur Beweise:

- [ ] **Prototyp**, nur zum Anfassen: Seitenleiste, Projekt-Übersicht, ein Board mit Bildern und PDF, Einstellungs-Panel, eine Text-Seite. Getestet wird er auf Mac und Windows anhand dieser Checkliste:
  - Trackpad: Scrollen mit Schwung, Pinch-Zoom, so weich wie in Freeform
  - echter Menübalken und Tastenkürzel (⌘ auf dem Mac, Strg auf Windows)
  - Rechtsklick-Menüs und Fensterverhalten (Vollbild, Größe ändern)
  - Drag & Drop aus Finder, Explorer und Browser, Bilder per Einfügen
  - Text: Markieren, Rechtschreibprüfung, Emoji-Auswahl, Diktat
  - Schrift, Dark Mode, Startzeit
- [ ] **Board-Stresstest** auf allen drei Geräten (Bildrate, Speicher)
- [ ] **Google-Login und Drive-Zugriff** auf Mac, Windows und iPhone, einschließlich der Frage, ob der Login nach mehr als 7 Tagen noch gilt
- [ ] **Sync-Test über Drive:** drei Geräte, Änderungen offline und durcheinander
- [ ] **Apple Kalender lesen** auf Mac und iPhone

→ Danach steht fest, ob es bei Flutter bleibt.

### Phase 1: Erry 0.1, im Alltag nutzbar

Ausführlicher Plan: [PHASE-1.md](PHASE-1.md).

- Seitenleiste mit Bereichen und Projekten, Projekt-Übersicht
- Text-Seiten
- Aufgaben mit Unteraufgaben und Fortschritt
- Heute mit Apple-Kalender-Terminen, Zuordnung zu Projekten, Spiegelung für Windows
- Suche, Papierkorb
- Sync über Drive für Mac, Windows und iPhone. Auf dem iPhone: Heute, Aufgaben, Text-Seiten.

### Phase 2: Board v1

Ausführlicher Plan: [PHASE-2.md](PHASE-2.md).


- Board-Seiten mit Arbeitsmodus und Seiten-Tabs
- Bilder, PDFs, Text, Formen, Haftnotizen
- Auswählen, Verschieben, Größe ändern, Drehen, Rückgängig
- Einstellungs-Panel und Standards
- Boards ansehen auf dem iPhone

### Phase 3: Sammeln und Drive

- Eingang, Teilen-Menü und Kamera auf dem iPhone
- Link-Vorschauen
- Drive-Browser, Dateien importieren oder verknüpfen, Datei-Karten für jedes Format

### Phase 4: Board v2

Ausführlicher Plan: [PHASE-4.md](PHASE-4.md).

- Ebenen, benannte Stile
- Rahmen in Papierformaten, PDF-Export
- Hilfslinien und Einrasten, Verbinder, Freihand

### Phase 5: Feinschliff

- Widgets, Versionsverlauf
- Termine auch auf Windows bearbeiten
- Überfällige Aufgaben deutlicher hervorheben
- Maßstab einstellen und messen

---

## 12. Risiken

| Risiko | Absicherung |
|---|---|
| Das Board läuft mit vielen großen Bildern und PDFs nicht flüssig, vor allem auf dem iPhone (Speicher) | Stress-Board ab Phase 0, Detailstufen und Speicherbudget von Anfang an, nie Originale direkt anzeigen |
| Die selbst gebaute Sync-Logik verliert Daten | einfaches, erprobtes Prinzip; automatische Tests mit simulierten Geräten offline; nichts wird endgültig gelöscht; Konfliktkopien; Backups |
| Fallstricke bei der Google-Anmeldung (eingeschränkte Berechtigung, Ablauf im Testmodus, Login auf Windows) | früh in Phase 0 testen |
| Das Mac-Gefühl von Flutter reicht nicht | Prototyp mit Checkliste vor dem ersten echten Feature; eigener Look statt Apple-Nachbau |
| Erry wächst zum Bastelprojekt | feste Begriffsliste (Abschnitt 4), „Bewusst nicht dabei“-Liste (Abschnitt 1), jede Phase muss im Alltag tragen |
| KI-geschriebener Code wird schwer wartbar | klare Paketgrenzen, Tests für Board-Logik und Sync, kleine Schritte mit Git, Leitplanken in `CLAUDE.md` |
| Kosten | nur das Apple Developer Program (99 $ pro Jahr, sonst laufen iPhone-Installationen nach 7 Tagen ab), eventuell später Google One |

---

## 13. Offene Punkte

- Ergebnis des Prototyps: Bleibt es endgültig bei Flutter?
- Wie viel Speicher wird gebraucht, und reichen 15 GB Google Drive?
- Wie wird die Windows-Version gebaut: Flutter auf dem PC oder GitHub Actions?
- Git-Repository und privates GitHub-Repository einrichten
- Termine auf Windows bearbeiten (Phase 5)
- Reicht die Zahl auf dem Aufgaben-Knopf, oder sollen überfällige Aufgaben auffälliger sein? Das wird im Alltag entschieden.

---

## 14. Entscheidungsprotokoll

| Datum | Entscheidung | Grund |
|---|---|---|
| 30.11.2026 | Eine Codebasis mit etwa 90 % Mac-Gefühl statt zwei nativer Apps | Windows ist gleichwertig, eine Person baut allein |
| 30.11.2026 | Flutter statt nativ oder Web-Technik (unter Vorbehalt des Prototyps) | eigene Rendering-Engine fürs Board, eine Codebasis, kein Website-Gefühl |
| 30.11.2026 | Kein Liquid Glass, eigener Look, gleich auf Mac und Windows | Flutter hat kein echtes Liquid Glass, die Zusatzpakete sind auf dem Mac unreif |
| 30.11.2026 | Sync und Dateien im eigenen Google Drive, kein Server | keine monatlichen Kosten, die Daten bleiben beim Nutzer |
| 30.11.2026 | Keine Notion-Komplexität: Aufgaben, Checklisten und freier Text reichen | Erry soll produktiv machen, kein Bastelprojekt werden |
| 30.11.2026 | Erry ist allgemein nutzbar (Bereiche frei), nicht auf die Uni zugeschnitten | auch für App-Projekte, Gym und Privates |
| 30.11.2026 | Projekt = leichte Übersicht + Seiten (Board oder Text); der Arbeitsmodus bleibt, bis man selbst zurückgeht | die volle Übersicht wirkte zu pflegeintensiv, der Fokus soll auf dem Hauptmedium liegen |
| 30.11.2026 | Keine eigene Sammlung pro Projekt, gesammelt wird aufs Board oder in den Text, dazu ein globaler Eingang | weniger Pflege, so arbeitet man auch in Freeform |
| 30.11.2026 | Das iPhone ist Begleiter, kein iPad und kein Pencil | wird nicht genutzt |
| 30.11.2026 | Termine kommen aus dem Apple Kalender, für Windows gespiegelt | dort laufen bereits alle Kalender-Dienste zusammen |
| 30.11.2026 | Visueller Stil: Mischung D (angedockte Leisten mit Haarlinien, hellgrauer Rahmen mit weißen Aktiv-Karten, Glas mit Blur und Glow-Rand nur für Schwebendes), Details in STIL.md | neutral, ruhig, Eye Candy nur dort, wo es dem Board nicht im Weg ist |
| 30.11.2026 | Schrift der Oberfläche: Inter | am klarsten bei kleinen Größen, tritt hinter den Inhalt zurück, freie Lizenz für Mac und Windows |
| 30.11.2026 | Oberfläche graustufig, nur Projekt-Punkte in 8 gedämpften Tönen und Rot für Überfälliges | Farbe gehört den Inhalten, die Punkte helfen beim Wiederfinden |
| 30.11.2026 | Einstellungs-Panel des Boards angedockt statt aus Glas | eine große Glasfläche über dem bewegten Board kostet zu viel Leistung |
| 02.12.2026 | App-Symbol „Karten“ (Entwurf A von dreien) | zeigt, worum es geht: Seiten und Board, ruhig und hell wie die Oberfläche; Details in STIL.md, 13a |
| 01.12.2026 | Text-Editor: super_editor, gestaltet nach STIL.md | im Vergleich das bessere Tippgefühl und läuft mit aktuellem Flutter; AppFlowy sah von Haus aus schöner aus, baute aber nur mit dem GitHub-Stand. Die Optik kommt bei super_editor komplett aus Errys Tokens |
| 01.12.2026 | Flutter endgültig, ohne auf die Prototyp-Checkliste zu warten | alle messbaren Ziele aus Phase 0 deutlich erreicht; der Nutzer vertraut dem Ergebnis, Rückmeldungen zum Gefühl fließen in Phase 1 ein |
| 04.12.2026 | Board-Schriften: Inter, Newsreader, Jost, Syne, JetBrains Mono, Caveat (je eine Art), mitgeliefert | vom Nutzer an Claude übergeben; frei (OFL), variabel, auf Mac und Windows gleich, damit Boards nach dem Abgleich überall gleich aussehen |
| 06.12.2026 | Phase 2: Schritt 10 (Vorschau, Suche, Stresstest) vor Schritt 9 (iPhone) | Nutzer will erst den Desktop fertig haben und danach in eine Phase mit vielen kleinen Anpassungen gehen; das iPhone kommt danach |
| 07.12.2026 | Phase 3 freigegeben (PHASE-3.md): erst Desktop, iPhone mit Teilen-Menü am Schluss | wie bei Phase 2 gewünscht: Desktop fertig, dann iPhone |
| 07.12.2026 | Eingang: Einsortiertes verschwindet aus dem Eingang | Eingang bleibt eine leere Ablage statt einer zweiten Sammlung; nichts wird gelöscht, ⌘Z holt es zurück |
| 07.12.2026 | Verknüpfte Drive-Dateien öffnen über „Google Drive für Desktop“, sonst im Browser, nie als heruntergeladene Kopie | Änderungen in DWG, SketchUp usw. müssen im Drive ankommen |
| 07.12.2026 | Datei-Karten öffnen eine schreibgeschützte Kopie | Erry legt Dateien nach Inhalt ab; Änderungen an einer Kopie gingen still verloren. Wer bearbeiten will, nimmt die Drive-Verknüpfung (Schritt 5) |
| 07.12.2026 | Link-Karten öffnen auch per Doppelklick (zusätzlich zu ⌘-Klick und Kontextmenü) | gleich wie Datei-Karten; Text gibt es auf Link-Karten nicht zu bearbeiten |
| 07.12.2026 | Eingangs-Spalte links neben der Seite, angedockt (Rahmen-Material) statt schwebend wie das Aufgaben-Panel | ein schwebendes Panel schließt beim Klick daneben und verdeckt das Board; zum Ziehen muss beides gleichzeitig sichtbar bleiben |
| 07.12.2026 | Bilder, Links und Dateien in Text-Seiten als eigene Blöcke (ganze Zeile), nicht im Fließtext | lesbar wie in Notizen, einfach zu synchronisieren; ältere Apps zeigen den Namen als Absatz |
| 07.12.2026 | Einfügen in Text-Seiten über das Kontextmenü statt eines „/“-Menüs | ein Weg weniger zu lernen; Rechtsklick kennt man vom Board |
| 07.12.2026 | ⌘V in Text-Seiten: Text hat Vorrang, außer bei kopierten Dateien | Word und Pages legen kopiertem Text ein Bild bei, das sonst statt des Textes eingefügt würde |
| 07.12.2026 | Verknüpfen nur auf Boards; Eingang und Text-Seiten importieren aus dem Drive | Arbeitsdateien gehören aufs Board; im Text und Eingang reicht eine Kopie, das hält beides einfach |
| 07.12.2026 | Verknüpfte Drive-Dateien sind immer Datei-Karten, auch Bilder und PDFs | das Drive-Zeichen und „im Programm öffnen“ gibt es nur dort; wer ein Bild zeigen will, importiert es |
| 07.12.2026 | Verknüpfte Dateien werden alle 3 Minuten geprüft (solange das Board offen ist) | erfüllt „nach spätestens fünf Minuten aktuell“ mit Luft für eine langsame Verbindung |
| 07.12.2026 | iPhone-Schritt (Phase 3, Schritt 7) erneut verschoben | auf Wunsch; erst Mac und Windows im Alltag festigen |
| 07.12.2026 | Feedback-Runde 1 vor Phase 4 (PHASE-3.md): rechte Leiste mit Reitern, Zurück/Vor, aufklappbare Projekte in der Seitenleiste, Vorschau in Erry mit Leertaste für Quick Look, Bilder im Text mit Griffen | Ergebnis des ersten Ausprobierens; Bedienung vor neuen Board-Funktionen |
| 07.12.2026 | Kopieren aus Text-Seiten mit HTML und Klartext mit Aufzählungszeichen | Listen und Format sollen in Word, Pages und Notizen erhalten bleiben |
| 08.12.2026 | Zurück/Vor-Verlauf nur für die laufende Sitzung | nach dem Neustart öffnet Erry ohnehin am letzten Ort |
| 08.12.2026 | Rechte Leiste mit Reitern (Feedback-Runde 1, Punkt 11) zurückgenommen: rechts bleibt nur das Einstellungs-Panel, Aufgaben und Termine bleiben schwebende Panels | nach dem Ausprobieren auf Wunsch |
| 08.12.2026 | Zurück/Vor-Pfeile in der Seitenleiste neben der Ampel statt in der Topbar | gehören zur Navigation, die Topbar bleibt fürs Projekt frei |
| 08.12.2026 | Oberfläche samt Board am Rechner um 1,15 vergrößert (STIL.md, Skalierung), fest statt einstellbar | Vergleich mit Freeform; wenige Optionen beim Organisieren |
| 08.12.2026 | Vergrößerung zurück auf 100 % (Faktor 1), Mechanismus bleibt | nach dem Ausprobieren auf Wunsch |
| 13.12.2026 | Phase 4 freigegeben (PHASE-4.md): Reihenfolge Ausrichten, Gruppen, Rahmen, Export, Ebenen, Stile, Pfeile, Freihand; Ebenen-Liste im Einstellungs-Panel; Rahmen schneiden ab; Export als PDF und PNG/JPG | erst was Abgaben braucht, dann Ordnung, dann neue Werkzeuge |
| 13.12.2026 | Gruppen-Rahmen bleibt ungedreht und folgt immer dem Umriss der Teile; Doppelklick geht in die Gruppe | einfach und robust (kein veralteter Rahmen nach Änderungen darin); gedrehte Gruppen-Rahmen wie in Freeform erst, wenn sie fehlen |
| 13.12.2026 | PDF-Export rastert Text und Formen mit 300 dpi statt Vektoren, Text unsichtbar darüber (durchsuchbar); Bilder im Original | variable Schriften lassen sich im PDF nicht mit Gewicht einbetten; so sieht das PDF genau aus wie in Erry |
| 13.12.2026 | Ebenen als unsichtbare Board-Elemente statt eigener Tabelle; Grundebene mit fester Kennung pro Seite | gleiche Sync-, Rückgängig- und Papierkorb-Wege wie alles auf dem Board, kein weiteres Schema |
| 13.12.2026 | Benannte Stile in eigener Tabelle (Schema 11); Element verweist per `stilId`, eigene Werte sind Abweichungen | Stile gelten über Boards hinweg (Projekt oder App) und ändern alle Elemente mit, ohne sie einzeln umzuschreiben |
| 13.12.2026 | Verbinder speichern nur, woran sie hängen; die Lage rechnet die Szene bei jedem Stand neu | verschieben ändert nur das Element, keine Sync-Konflikte an der Linie, mitwandern auch live |
| 13.12.2026 | Freihand als eigene Element-Art mit relativen Punkten im Stil; Radierer löscht nur ganze Striche | eigener Standard für den Stift, Skalieren ohne Umrechnen, kein Suchindex-Müll |
| 13.12.2026 | Updates für Windows mit einem Klick über GitHub-Releases (Tag „v…“ baut und veröffentlicht den Installer); das Repo wird dafür öffentlich, Zugangsdaten liegen nie im Repo | keine Serverkosten, kein Einrichten am PC; Mac bleibt bei der Installation durch Claude (Sandbox, keine Signatur) |
