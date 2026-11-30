# Erry – Plan für Phase 0

**Stand:** 30. November 2026
**Status:** Abgeschlossen am 01.12.2026. Entscheidung: Flutter (ohne auf die Checkliste zu warten). Einige Tests mit dir stehen noch aus (siehe „Noch offen“), sie werden nachgetragen.
**Grundlage:** [KONZEPT.md](KONZEPT.md) (Abschnitt 11) und [STIL.md](STIL.md)

## Worum es in Phase 0 geht

Phase 0 baut noch keine Features. Sie beantwortet die Fragen, die später teuer würden, wenn sie falsch beantwortet sind:

1. Fühlt sich Flutter auf dem Mac gut genug an?
2. Bleibt das Board mit vielen großen Bildern und PDFs flüssig?
3. Funktionieren Google-Login und Drive-Zugriff auf allen drei Geräten?
4. Funktioniert Sync über Drive zuverlässig?
5. Lässt sich der Apple Kalender lesen?

Die Fragen 1 und 2 entscheiden über Flutter. Deshalb kommen sie zuerst. Fällt eine davon durch, halten wir an und entscheiden neu, bevor Zeit in die anderen fließt.

## Was bleibt, was weggeworfen wird

- **Bleibt:** das Repository, die Paketstruktur, die automatischen Builds und das Design-System-Paket mit den Tokens aus STIL.md.
- **Wird nicht übernommen:** der Code der Tests (Schritte 3 bis 7). Er liegt im Ordner `spikes/` und dient nur zum Lernen. Phase 1 baut auf dem Gelernten sauber neu auf, statt Versuchscode weiterzuschleppen.

## Ablauf

```
1 Vorbereitung
2 Gerüst
3 Prototyp ──┐
4 Stresstest ┴─ Zwischenentscheidung: Flutter ja oder nein
5 Google-Login und Drive
6 Sync über Drive
7 Apple Kalender
8 Auswertung und Entscheidung
```

Jeder Schritt endet mit einem klaren „Fertig, wenn …“. Erst dann beginnt der nächste.

---

### Schritt 1: Vorbereitung

**Ziel:** Alle Werkzeuge und Konten sind bereit.

| Aufgabe | Wer |
|---|---|
| Git-Repository im Projektordner anlegen, erster Commit mit `docs/` und `CLAUDE.md` | Claude |
| Privates GitHub-Repository anlegen und verbinden (nur mit deiner Zustimmung) | Claude, du stimmst zu |
| Flutter auf dem Mac installieren (über Homebrew) und `flutter doctor` durchgehen, bis macOS und iOS grün sind | Claude, du gibst Passwort-Abfragen frei |
| Die installierte Flutter-Version in diesem Dokument festhalten. Alle Geräte und die automatischen Builds nutzen genau diese Version. | Claude |
| Xcode mit deiner Apple-ID verbinden, damit Erry aufs iPhone kann (kostenlos, die App läuft dann je 7 Tage) | du |
| Windows-Weg festlegen (siehe Hinweis unten) | du entscheidest |

**Fertig, wenn:**
- `flutter doctor` für macOS und iOS keine Fehler mehr zeigt.
- Das Repository liegt auf GitHub, und der erste Commit ist drin.
- Der Windows-Weg ist entschieden.

**Hinweis zu Windows:** Flutter baut Windows-Apps nur auf Windows. Es gibt zwei Wege:
- **GitHub baut automatisch.** Du lädst die fertige App herunter und startest sie auf dem PC. Das kostenlose Kontingent für private Repositories reicht dafür: Windows-Minuten zählen doppelt, Mac-Minuten zehnfach. Mac-Builds machen wir deshalb auf deinem Mac.
- **Flutter auf deinem PC.** Dafür brauchst du Visual Studio 2022 mit dem Paket „Desktopentwicklung mit C++“. Das ist schneller zum Ausprobieren, aber mehr Einrichtung.

Ich empfehle, mit GitHub anzufangen. Windows meldet beim ersten Start einer nicht signierten App eine SmartScreen-Warnung. Für dich ist das unkritisch.

**Hinweis zum Apple Developer Program (99 $ pro Jahr):** Für Phase 0 noch nicht nötig. Erst wenn Erry dauerhaft auf dem iPhone laufen soll (ab Phase 1).

---

### Schritt 2: Gerüst

**Ziel:** Die Grundstruktur aus KONZEPT.md (Abschnitt 3) steht und wird automatisch geprüft.

| Aufgabe | Wer |
|---|---|
| Repository als Dart-Workspace anlegen (eingebaut, kein Zusatzwerkzeug) mit den Paketen `erry_core`, `erry_data`, `erry_board`, `erry_drive`, `erry_ui` und der App `app` | Claude |
| Strenge Code-Prüfregeln (Linting) und automatische Formatierung | Claude |
| `erry_ui`: alle Tokens aus STIL.md als Code (Farben hell und dunkel, Radien, Abstände, Schriftskala, Schatten, Glas-Rezepte, Bewegungszeiten), Inter als mitgelieferte Schrift | Claude |
| Eine kleine Musterseite in der App, die alle Tokens anzeigt (zum Abgleich mit der Materialstudie) | Claude |
| Automatische Prüfung bei jedem Push: Code-Prüfung und Tests. Windows-Build als herunterladbare Datei nur auf Abruf („Run workflow“ auf GitHub). | Claude |
| Ordner `spikes/` für die Versuchs-Apps der Schritte 3 bis 7 | Claude |

**Fertig, wenn:**
- `app` startet auf dem Mac und zeigt die Musterseite.
- Die Musterseite stimmt in Farben, Radien und Schrift sichtbar mit Variante D der Materialstudie überein. Du schaust drüber.
- Ein auf Abruf gestarteter Build auf GitHub erzeugt eine Windows-Version, die auf deinem PC startet.

---

### Schritt 3: Prototyp für das Mac-Gefühl

**Ziel:** Ein Klick-Prototyp zum Anfassen, gebaut nach STIL.md. Er beantwortet die Frage, ob sich Flutter auf Mac und Windows gut genug anfühlt.

**Inhalt des Prototyps**
- Fenster nach STIL.md, Abschnitt 2:
  - Mac: ohne Titelleiste, Ampel-Knöpfe in der Seitenleiste
  - Windows: eigene Fensterknöpfe in der Topbar
- Seitenleiste (einklappbar), Topbar mit Seiten-Tabs, die Projekt-Übersicht und der Arbeitsmodus
- Ein Board mit einigen Bildern und einem PDF: verschieben, zoomen, auswählen, Elemente bewegen
- Werkzeugpalette und Aufgaben-Panel aus Glas, Einstellungs-Panel angedockt
- Ein Dialog „Neues Projekt“ mit unscharfem Hintergrund
- Eine Text-Seite mit einfachem Editor (Überschrift, Absatz, Liste, Checkbox, Bild)
- Nativer Menübalken auf dem Mac, Tastenkürzel, Rechtsklick-Menüs
- Bilder per Drag & Drop aus Finder, Explorer und Browser sowie per Einfügen

**Checkliste**, die du auf Mac und Windows ausfüllst:

| Prüfpunkt | Mac | Windows |
|---|---|---|
| Trackpad: Scrollen mit Schwung, Pinch-Zoom, so weich wie in Freeform | | |
| Maus: Mausrad, Zoom mit Strg bzw. ⌘ | | |
| Menübalken und Tastenkürzel fühlen sich richtig an | | |
| Rechtsklick-Menüs | | |
| Fensterverhalten: Vollbild, Größe ändern, Doppelklick auf Topbar, unter Windows Snap-Layouts | | |
| Drag & Drop aus Finder, Explorer und Browser | | |
| Bilder per Einfügen (⌘V bzw. Strg+V) | | |
| Text: Markieren, Kopieren, Emoji-Auswahl, Diktat | | |
| Text: Rechtschreibprüfung (siehe Hinweis) | | |
| Schrift wirkt scharf und sauber | | |
| Glas, Schatten und Glow-Rand wirken wie in der Materialstudie | | |
| Startzeit fühlt sich schnell an | | |
| Gesamteindruck: „Das ist eine richtige App“ | | |

**Fertig, wenn:** Der Prototyp läuft auf Mac und Windows, du hast ihn 2 bis 3 Tage nebenbei benutzt, und die Checkliste ist ausgefüllt.

**Ehrlicher Hinweis:** Flutter unterstreicht Tippfehler auf Mac und Windows nach meinem Wissensstand nicht automatisch, sondern nur auf dem iPhone. Ob sich das mit vertretbarem Aufwand nachrüsten lässt, klärt dieser Schritt. Ist es dir sehr wichtig, ist das ein echter Minuspunkt für Flutter.

---

### Schritt 4: Board-Stresstest

**Ziel:** Messen, ob das Board unter Last flüssig bleibt. Das ist der zweite Teil der Flutter-Entscheidung.

**Das Stress-Board** (KONZEPT.md, Abschnitt 6):
- 1000 Elemente, darunter 300 große Fotos (4000 × 3000)
- ein 80-seitiger PDF-Plansatz
- Text und Haftnotizen

Die Testbilder und das PDF erzeugt ein kleines Programm selbst. Es muss also nichts heruntergeladen werden.

**Gemessen wird** auf Mac, Windows und iPhone, jeweils mit und ohne Glas:

| Messung | Ziel | Mac | Windows | iPhone |
|---|---|---|---|---|
| Bildrate beim Verschieben | 95 % der Bilder in der Zeit, die der Bildschirm vorgibt (16,7 ms bei 60 Hz, 8,3 ms bei 120 Hz) | | | |
| Bildrate beim Zoomen | wie oben | | | |
| Speicher | iPhone unter 600 MB, Mac und Windows unter 1,5 GB | | | |
| Zeit, bis das Board steht | unter 1 Sekunde, Bilder dürfen danach scharf nachladen | | | |
| PDF scharf nach dem Hineinzoomen | unter 0,5 Sekunden | | | |

Dafür werden die Techniken aus KONZEPT.md (Abschnitt 6) bereits umgesetzt: eigene Zeichenschicht, räumlicher Index, Bilder in Detailstufen, PDF-Kacheln, getrennte Schicht für die Auswahl.

**Fertig, wenn:** Die Tabelle ist ausgefüllt. Werden die Ziele verfehlt, ist entweder klar, welche Technik fehlt, oder klar, dass Flutter es nicht schafft.

→ **Zwischenentscheidung:** Sind die Schritte 3 und 4 gut, bleibt es bei Flutter. Wenn nicht, halten wir hier an und entscheiden neu.

---

### Schritt 5: Google-Login und Drive

**Ziel:** Erry kann sich auf Mac, Windows und iPhone bei deinem Google-Konto anmelden und mit Drive arbeiten.

| Aufgabe | Wer |
|---|---|
| Google-Cloud-Projekt in deinem Konto anlegen, Drive API einschalten, Zustimmungsseite einrichten. Ich führe dich Schritt für Schritt durch, die Klicks und Bestätigungen machst du selbst. | du, mit Anleitung |
| Anmeldedaten für Desktop (Mac und Windows) und iPhone anlegen. Sie kommen nie ins Repository. | du, mit Anleitung |
| Versuchs-App: anmelden, Dateien auflisten, eine Datei herunterladen, im Erry-Ordner eine Datei anlegen und wieder lesen | Claude |
| Login-Daten sicher speichern (Schlüsselbund auf Mac und iPhone, Anmeldeinformationsverwaltung unter Windows) | Claude |

**Fertig, wenn:**
- Alle vier Aktionen klappen auf allen drei Geräten.
- Der Login gilt nach mehr als 7 Tagen noch, ohne erneute Anmeldung. Dafür einen Termin in 8 Tagen setzen.

**Hinweis:** Beim Login erscheint ein Warnhinweis „Google hat diese App nicht überprüft“. Das ist für eine private App normal (KONZEPT.md, Abschnitt 10).

---

### Schritt 6: Sync über Drive

**Ziel:** Das Sync-Prinzip aus KONZEPT.md (Abschnitt 9) funktioniert, auch offline und durcheinander.

| Aufgabe | Wer |
|---|---|
| Lokale Datenbank, Änderungsprotokoll und Zeitlogik (Hybrid Logical Clock) als kleiner Kern | Claude |
| Automatischer Test: drei simulierte Geräte machen zufällige Änderungen, offline und online durcheinander, und müssen am Ende denselben Stand haben | Claude |
| Konfliktkopie: dieselbe Text-Seite auf zwei Geräten offline geändert, danach existieren beide Fassungen | Claude |
| Versuchs-App: eine einfache Aufgabenliste, die über Drive zwischen Mac, Windows und iPhone synchronisiert | Claude |
| Alltagstest: Aufgaben auf einem Gerät ändern, auf einem anderen nachsehen, auch mit einem Gerät im Flugmodus | du |

**Fertig, wenn:**
- Der automatische Test mit 10 000 zufälligen Änderungen immer denselben Endstand ergibt.
- Auf den echten Geräten kommen Änderungen in unter 30 Sekunden an.
- Offline-Änderungen gehen nicht verloren.

---

### Schritt 7: Apple Kalender

**Ziel:** Erry liest Termine aus dem Apple Kalender und gibt sie an Windows weiter.

| Aufgabe | Wer |
|---|---|
| Kleines Swift-Modul für den Apple Kalender (EventKit) auf Mac und iPhone | Claude |
| Berechtigung erfragen, Termine der nächsten 8 Wochen lesen | Claude |
| Termine über den Sync aus Schritt 6 spiegeln, Windows zeigt sie an | Claude |

**Fertig, wenn:**
- Deine echten Termine, auch die aus anderen Kalender-Diensten, erscheinen auf Mac und iPhone.
- Nach einem Sync erscheinen sie auch unter Windows.

---

### Schritt 8: Auswertung und Entscheidung

| Aufgabe | Wer |
|---|---|
| Ergebnisse aller Schritte hier eintragen | Claude |
| Endgültige Entscheidung zu Flutter im Entscheidungsprotokoll (KONZEPT.md, Abschnitt 14) | gemeinsam |
| STIL.md anpassen, falls Glas zu teuer war oder etwas anders wirkt als in der Studie | Claude |
| Plan für Phase 1 schreiben | Claude |

**Fertig, wenn:** Die Entscheidung steht und Phase 1 ist geplant.

---

## Was du in Phase 0 selbst tun musst

- GitHub-Repository und Passwort-Abfragen bei der Installation freigeben (Schritt 1)
- Xcode mit deiner Apple-ID verbinden und das iPhone anschließen (Schritt 1)
- Den Windows-Weg wählen und die Windows-Builds auf dem PC starten (Schritte 1 und 2)
- Den Prototyp 2 bis 3 Tage benutzen und die Checkliste ausfüllen (Schritt 3)
- Das Google-Cloud-Projekt nach Anleitung einrichten (Schritt 5)
- Sync und Kalender im Alltag ausprobieren (Schritte 6 und 7)

Alles andere übernehme ich. Nach jedem Schritt bekommst du eine kurze Zusammenfassung, was fertig ist und was du ausprobieren sollst.

## Ergebnisse


| Schritt | Ergebnis | Datum |
|---|---|---|
| 1 Vorbereitung | Fertig. Git-Repository und privates GitHub-Repository (yyusvf/erry) stehen, Flutter ist installiert, Apple-ID ist in Xcode angemeldet, der iOS-Simulator lädt. Windows-Weg: GitHub baut automatisch. | 30.11.2026 |
| 2 Gerüst | Fertig. Workspace, erry_ui mit allen Tokens und Inter, Musterseite (hell und dunkel), Tests und GitHub-Prüfung stehen. Erster Lauf: Prüfung 1:40 min, Windows-Build 6 min, erfolgreich. Windows-Build danach auf „nur auf Abruf“ umgestellt. Musterseite von dir auf dem Mac abgenommen. Start auf dem PC noch nicht bestätigt. | 30.11.2026 |
| 3 Prototyp | Gebaut, läuft auf dem Mac. Wartet auf deinen Test mit der Checkliste (Mac und Windows). Hinweis: Das Paket für Zwischenablage (super_native_extensions) unterstützt den neuen Swift Package Manager noch nicht. Flutter warnt, dass das künftig ein Fehler wird. | 30.11.2026 |
| 4 Stresstest | Mac fertig (30.11.2026): alle Ziele erreicht, siehe unten. Offen: Windows (Build auf Abruf „stresstest“) und iPhone (braucht echtes Gerät). | 30.11.2026 |
| 5 Google/Drive | Mac fertig (01.12.2026): Login über den Browser, Hinweis „nicht überprüft“ wie erwartet. Gespeicherte Anmeldung greift nach Neustart. 100 Dateien aufgelistet (0,7 s), 21,8 MB heruntergeladen (3,4 MB/s), Ordner „Erry“ angelegt, Testdatei geschrieben und unverändert zurückgelesen, danach in den Papierkorb. Windows-Build mit Zugangsdaten aus GitHub-Geheimnis steht. iPhone (Simulator, 01.12.2026): Login über Google Sign-In, alle vier Aktionen bestanden (21,8 MB mit 4,9 MB/s), Sync holte die Aufgabe des zweiten Geräts. Offen: Login auf Windows durch dich, echtes iPhone, Login nach mehr als 7 Tagen (prüfen am 08.12.2026), sichere Ablage im Schlüsselbund auf Mac/Windows. | 01.12.2026 |
| 6 Sync | Kern fertig und getestet (spikes/sync), dazu sauberer Neustart (Gerät liest seine alten Änderungen und nummeriert weiter). Echte Ablage im Drive (Ordner „Erry/sync“, Bündel je Gerät) läuft: Ein zweites Gerät legte eine Aufgabe an, der Mac hatte sie nach dem nächsten Abgleich (1,1 s, alle 15 s automatisch). Offen: dein Alltagstest Mac ↔ PC, auch im Flugmodus. Bekannte Lücke im Versuch: noch nicht hochgeladene Änderungen gehen verloren, wenn die App offline geschlossen wird (in Phase 1 lokal gespeichert). | 01.12.2026 |
| 7 Kalender | Mac fertig: Swift-Modul (EventKit) liest alle im Apple Kalender angebundenen Kalender, bei dir 74 Termine aus 2 Kalendern in 54 ms. Projekt-Regeln (Kalender/Stichwort, von Hand hat Vorrang) und Spiegelung für Windows über den Sync-Kern getestet: alle 74 kamen an, Entfallenes landet im Papierkorb. iPhone-Fassung baut. Voller Kalenderzugriff braucht mindestens macOS 14 und iOS 17. Offen: Test auf dem echten iPhone, echte Spiegelung über Drive. | 30.11.2026 |
| 8 Entscheidung | Ausgewertet, siehe „Auswertung“ unten. Empfehlung: bei Flutter bleiben. Plan für Phase 1: docs/PHASE-1.md. | 01.12.2026 |

### Messwerte Schritt 4 (Mac)

MacBook mit externem Bildschirm, 60 Hz (Budget 16,7 ms), Fenster 1800 × 1100, Profil-Build. Stress-Board: 1000 Elemente, 300 Fotos 4000 × 3000, 80 Planseiten A1.

| Messung | Ziel | ohne Glas | mit Glas |
|---|---|---|---|
| Verschieben: Bilder im Budget | 95 % | 100 % (p95 1,9 ms, p99 2,8 ms) | 100 % (p95 3,5 ms, p99 4,1 ms) |
| Zoomen: Bilder im Budget | 95 % | 100 % (p95 5,8 ms, p99 7,3 ms, einzelner Ausreißer 30 ms) | 100 % (p95 4,8 ms, p99 6,2 ms, einzelner Ausreißer 25 ms) |
| Speicher | unter 1,5 GB | 236 MB | 307 MB |
| Board steht | unter 1 s | 0,06 s | 0,03 s |
| PDF scharf nach Hineinzoomen | unter 0,5 s | 0,08 s | 0,06 s |

Auch p99 liegt unter 8,3 ms, die Werte würden also auch für 120 Hz reichen. Flutter lief auf diesem Bildschirm mit 60 Hz, weil er so eingestellt ist. Glas kostet beim Verschieben etwa 1,5 ms pro Bild, das ist unkritisch.

**Flutter-Version:** 3.50.1 (stable, Dart 3.14.0), installiert am 30.11.2026 über Homebrew. Android und Web sind abgeschaltet, CocoaPods 1.17.0 ist installiert.

---

## Auswertung (01.12.2026)

### Was Phase 0 beweisen sollte und was herauskam

| Frage | Ergebnis | Sicherheit |
|---|---|---|
| Fühlt sich Flutter auf dem Mac gut genug an? | Prototyp läuft, eigene Fensterleiste mit Ampel-Knöpfen, nativer Menübalken, Glas wie in der Studie. Dein Urteil zum Gefühl steht noch aus. | mittel, bis deine Checkliste da ist |
| Bleibt das Board flüssig? | Mac: 100 % der Bilder im Budget, auch mit Glas, Speicher unter 310 MB. Die Werte reichen sogar für 120 Hz. | hoch für Mac, Windows und iPhone stehen aus |
| Google-Login und Drive auf allen Geräten? | Mac und iPhone (Simulator): Login, Auflisten, Herunterladen, Schreiben, Lesen bestanden. Windows ist gebaut. | hoch, 7-Tage-Test steht aus |
| Sync über Drive zuverlässig? | Kern: 5 × 10 000 zufällige Änderungen auf 3 Geräten immer gleich. Echt über Drive: Mac, iPhone und ein zweites Gerät gleichen ab. | hoch für die Logik, Alltagstest steht aus |
| Apple Kalender lesbar? | Mac: 74 Termine in 54 ms, Regeln und Spiegelung für Windows getestet. | hoch |

### Empfehlung

**Bei Flutter bleiben.** Alles, was messbar war, hat die Ziele deutlich erreicht. Kein Ergebnis spricht dagegen. Die endgültige Entscheidung treffen wir gemeinsam, sobald deine Checkliste zum Gefühl da ist. Fällt sie schlecht aus, prüfen wir genau die bemängelten Punkte, bevor neu entschieden wird.

### Gelernt – fließt in Phase 1 ein

- **Fenster:** Ampel-Knöpfe müssen nativ verschoben werden, damit sie mittig in der Topbar sitzen (Swift im Mac-Runner). Windows-Fensterknöpfe und Snap-Layouts kommen aus window_manager.
- **Textfelder brauchen ein Overlay** in der App (sonst Fehler beim Tippen). Für Text-Seiten muss in Phase 1 ein richtiger Editor ausgewählt werden.
- **Rechtschreibprüfung** auf Mac und Windows ist offen, Flutter bringt sie dort nicht von selbst mit.
- **Board-Technik** aus dem Stresstest (eine Zeichenschicht, Raster-Index, Detailstufen, Bild-Cache mit Budget) ist die Vorlage für Phase 2. Den einen kurzen Hänger beim Laden der Vollauflösung glätten wir dort.
- **Sync:** Die Bündel-Ablage im Drive funktioniert. Für Phase 1 fehlen noch: Änderungen lokal speichern, bevor sie hochgeladen sind, Gesamtstände zum Aufräumen alter Bündel und ein Sync, der nicht alle 15 Sekunden alles neu auflistet.
- **Login:** Desktop über den Browser, iPhone über Google Sign-In. Anmeldedaten gehören in Phase 1 in den Schlüsselbund bzw. die Windows-Anmeldeinformationsverwaltung.
- **Mindestversionen:** macOS 14 und iOS 17 (voller Kalenderzugriff).
- **Prüfen ohne deinen Bildschirm:** Prüfskript mit Flutter Driver und Screenshots, iPhone über den Simulator. Das bleibt Standard.
- **Warnung von Flutter:** Das Zwischenablage-Paket unterstützt den Swift Package Manager noch nicht. Beobachten, bei Bedarf ersetzen.

### Noch offen (wird nachgetragen)

- Prototyp-Checkliste auf Mac und PC (Schritt 3)
- Stresstest auf dem PC und einem echten iPhone (Schritt 4)
- Drive-Login und Sync-Alltagstest auf dem PC, auch im Flugmodus (Schritte 5 und 6)
- Login nach mehr als 7 Tagen, am 08.12.2026 (Schritt 5)
- Kalender auf einem echten iPhone (Schritt 7)
- Testdaten des Stresstests löschen (rund 1 GB auf dem Mac)

