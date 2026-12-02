# Erry – Plan für Phase 1: Erry 0.1

**Stand:** 01.12.2026
**Status:** Freigegeben am 01.12.2026, Schritte 1 bis 3 fertig, 4 weitgehend, 5 umgesetzt (Alltagstest offen)
**Grundlage:** [KONZEPT.md](KONZEPT.md) (Abschnitt 11), [STIL.md](STIL.md), Auswertung in [PHASE-0.md](PHASE-0.md)

## Ziel

Die erste Erry-Version, die du **im Alltag benutzt**. Sie läuft auf Mac und Windows, eine Begleit-Fassung auf dem iPhone, und alles synchronisiert über dein Drive.

**Drin:**
- Seitenleiste mit Bereichen und Projekten
- Projekt-Übersicht und Arbeitsmodus
- Text-Seiten
- Aufgaben mit Unteraufgaben und Fortschritt
- Heute mit Terminen aus dem Apple Kalender
- Suche und Papierkorb
- Sync über Drive

**Bewusst noch nicht drin:** das Board (Phase 2), der Eingang und das Teilen-Menü (Phase 3).

## Grundsätze für den Code

- **Diesmal echter Code.** Er kommt in die Pakete aus KONZEPT.md, Abschnitt 3, nicht nach `spikes/`. Aus den Versuchen übernehmen wir die Erkenntnisse und schreiben den Code sauber neu.
- **Jedes Paket hat Tests.** Daten und Sync sind am strengsten getestet, weil dort Datenverlust droht.
- **Alle Farben, Radien und Bewegungen** kommen aus `erry_ui` (STIL.md).
- **Nach jedem Schritt:** Prüfskript mit Screenshots im Chat, neueste Mac-Version öffnen, bei Bedarf ein Windows-Build auf Abruf.

## Ablauf

```
1 Daten und Modelle
2 Sync, fest eingebaut
3 Google-Anmeldung und Drive
4 App-Rahmen: Fenster, Seitenleiste, Topbar, Navigation
5 Projekte, Übersicht und Aufgaben
6 Text-Seiten
7 Heute und Kalender
8 Suche und Papierkorb
9 iPhone-Fassung
10 Auslieferung und Alltagstest
```

---

### Schritt 1: Daten und Modelle

**Ziel:** Alles, was Erry speichert, ist sauber beschrieben und liegt lokal in einer Datenbank.

- `erry_core`: die Modelle aus KONZEPT.md, Abschnitt 5 (Bereich, Projekt, Seite, Aufgabe, Kalender-Regel) und ihre Regeln, etwa wie der Fortschritt berechnet wird
- `erry_data`: eine lokale Datenbank (SQLite über das Paket drift) mit Migrationen, damit spätere Versionen alte Daten weiterlesen können
- Löschen heißt Papierkorb: Ein Eintrag wird nur als gelöscht markiert und nach 30 Tagen ausgeblendet, nie endgültig entfernt

**Fertig, wenn:** Modelle und Datenbank getestet sind. Der Test zeigt, dass eine Datenbank aus einer älteren Version sauber übernommen wird.

### Schritt 2: Sync, fest eingebaut

**Ziel:** Der Sync aus Phase 0, jetzt so, dass nichts verloren gehen kann.

- Jede Änderung landet zuerst in der lokalen Datenbank und erst dann im Ausgang. So überlebt sie einen Absturz und offline geschlossene Apps.
- Gesamtstände (Snapshots) in Drive, alte Bündel werden aufgeräumt. Ein neues Gerät startet schnell.
- Abgleich nur, wenn sich etwas geändert hat (Drive meldet Änderungen), statt alle 15 Sekunden alles aufzulisten
- Konfliktkopien für Text-Seiten wie im Versuch
- Simulationstests mit 3 Geräten, auch mit Abstürzen mitten im Hochladen

**Fertig, wenn:** Die Simulationstests auch mit Abstürzen immer denselben Endstand ergeben.

### Schritt 3: Google-Anmeldung und Drive

**Ziel:** `erry_drive` meldet an, merkt sich das sicher und stellt die Drive-Ablage bereit.

- Desktop über den Browser, iPhone über Google Sign-In, wie im Versuch
- Anmeldedaten im Schlüsselbund (Mac, iPhone) bzw. in der Windows-Anmeldeinformationsverwaltung
- Verständliche Meldungen bei „offline“, „Anmeldung abgelaufen“ und „Drive voll“

**Fertig, wenn:** Anmelden, Neustart und Abmelden auf Mac, Windows und iPhone klappen und kein Token mehr in einer einfachen Datei liegt.

### Schritt 4: App-Rahmen

**Ziel:** Das Fenster und die Navigation aus dem Prototyp, jetzt richtig gebaut.

- Fensterleiste Mac und Windows (Ampel-Knöpfe mittig, Snap-Layouts), Seitenleiste mit Bereichen und Projekten, Topbar
- Projekt öffnen am letzten Ort, Zurück zur Übersicht (⌘↑ bzw. Alt+↑), Tastenkürzel, nativer Menübalken auf dem Mac
- Bausteine in `erry_ui`: Knopf, Listeneintrag, Textfeld, Dialog, Panel aus Glas, Kontextmenü
- Hell und Dunkel. Der Dunkelmodus wird dabei visuell geprüft, STIL.md wird festgelegt.

**Fertig, wenn:** Die leere App sich auf Mac und Windows wie der Prototyp anfühlt und deine bis dahin gesammelten Rückmeldungen eingearbeitet sind.

### Schritt 5: Projekte, Übersicht und Aufgaben

- Bereiche und Projekte anlegen, umbenennen, sortieren, Farbe wählen, in den Papierkorb legen
- Projekt-Übersicht (KONZEPT.md, Abschnitt 4) mit Seiten-Vorschauen, Aufgaben und Terminen
- Aufgaben: Unteraufgaben beliebig tief, „fällig am“ und „geplant für“, Fortschritt, Aufgaben-Panel in der Topbar, Überfälliges rot

**Fertig, wenn:** Du deine echten Uni-Projekte und Aufgaben in Erry pflegen kannst und alles auf dem zweiten Gerät ankommt.

### Schritt 6: Text-Seiten

- **Zuerst ein kurzer Vergleich der Editoren** (super_editor, AppFlowy-Editor) am Tippgefühl: Markieren, Emoji, Diktat und Rechtschreibung. Du entscheidest mit.
- Inhalt in einem eigenen Format speichern, damit der Editor später austauschbar bleibt (KONZEPT.md, Abschnitt 7)
- Überschriften, Listen, Checkboxen, Bilder und Links. Eine Zeile lässt sich zur Aufgabe machen.

**Fertig, wenn:** Du eine Vorlesung darin mitschreiben kannst, ohne dass dich etwas stört.

### Schritt 7: Heute und Kalender

- Termine aus dem Apple Kalender (Mac, iPhone), Spiegelung für Windows
- Kalender-Regeln pro Projekt, dazu Zuordnung von Hand
- Heute: Aufgaben fällig oder geplant für heute, Termine von heute und der Woche, Überfälliges

**Fertig, wenn:** „Heute“ morgens zeigt, was ansteht, auf allen drei Geräten.

### Schritt 8: Suche und Papierkorb

- Volltextsuche über Projekte, Text-Seiten und Aufgaben (SQLite FTS5), Schnellsuche mit ⌘K bzw. Strg+K im Glas-Overlay
- Papierkorb ansehen und wiederherstellen

**Fertig, wenn:** Ein Wort aus einer alten Mitschrift in unter einer halben Sekunde gefunden wird.

### Schritt 9: iPhone-Fassung

- Tab-Leiste aus Glas: Heute, Projekte, Suche
- Aufgaben abhaken und anlegen, Text-Seiten lesen und schreiben, Panels als Sheets von unten

**Fertig, wenn:** Du unterwegs Aufgaben pflegen und mitschreiben kannst.

### Schritt 10: Auslieferung und Alltagstest

- **Mac:** Erry als richtige App im Programme-Ordner, mit eigenem Symbol (STIL.md, offener Punkt)
- **Windows:** Erry als installierbares Paket
- **iPhone:** Ohne Apple Developer Program (99 $ pro Jahr) läuft Erry nur 7 Tage am Stück, danach muss neu installiert werden. Für den Alltag empfiehlt sich das Programm ab hier.
- Regelmäßiges Backup als Export in dein Drive
- **Alltagstest:** 1 bis 2 Wochen echte Nutzung, Fehlerliste, Nachbessern

**Fertig, wenn:** Du Erry 2 Wochen lang statt deiner bisherigen Werkzeuge für Aufgaben und Mitschriften benutzt hast, ohne Datenverlust.

---

## Was du in Phase 1 tun musst

- Rückmeldungen zum Prototyp, wann immer dir etwas auffällt
- Den Editor mit aussuchen (Schritt 6)
- Echte Projekte und Aufgaben eintragen und Erry benutzen (ab Schritt 5)
- Entscheiden, ob und wann du dem Apple Developer Program beitrittst (Schritt 10)

## Ergebnisse

| Schritt | Ergebnis | Datum |
|---|---|---|
| 1 Daten | Fertig. erry_core: Modelle, IDs (UUID v7), Reihenfolge ohne Sync-Konflikte, Fortschritt, Papierkorb-Regeln (10 Tests). erry_data: lokale SQLite-Datenbank (drift), Zugriffsschicht ErryDaten, Papierkorb für Projekte und Aufgaben samt Wiederherstellen, festgehaltenes Schema v1 mit Prüfung für künftige Updates (10 Tests). | 01.12.2026 |
| 2 Sync | Fertig (Logik, Ablage folgt in Schritt 3). Sync-Motor in erry_data: Feldspeicher als Wahrheit, Lese-Tabellen daraus, Ausgang auf der Festplatte, „letzter gewinnt“ pro Feld, Konfliktkopien für Text-Dokumente, Gesamtstände, Start neuer Geräte daraus, Aufräumen alter Bündel. Schema 1 → 2 mit geprüfter Migration (übernimmt bestehende Daten in den Sync; die Prüfung fand dabei einen vergessenen Index). Simulation: 3 × 1500 zufällige Änderungen auf 3 Geräten mit Ausfällen, Abstürzen und falschen Uhren, danach Aufräumen und ein neues Gerät – immer derselbe Stand. Gegenprobe: ein absichtlich eingebauter Fehler wird erkannt. 16 Tests. | 01.12.2026 |
| 3 Anmeldung | Fertig, bis auf den Test in der App. erry_drive: Anmeldung Desktop (Browser) und iPhone (Google Sign-In), gespeichert im Schlüsselbund bzw. in der Windows-Anmeldeinformationsverwaltung; Drive-Ablage für den Sync-Motor mit Änderungsmeldungen statt Auflisten; verständliche Fehler (offline, Anmeldung abgelaufen, Drive voll, Drosselung). Test gegen das echte Drive (Testordner): zwei Geräte, Stände, Aufräumen, neues Gerät – bestanden. Drive meldet Änderungen mit rund 10 s Verzögerung; sichtbar nach 12,5 s. Abgleich ohne Neues: höchstens 2 Anfragen. Offen: Schlüsselbund und Windows-Speicher im echten App-Betrieb prüfen (Schritt 4). | 01.12.2026 |
| 4 App-Rahmen | Weitgehend fertig: echte App mit Datenbank, Sync und Google-Anmeldung. Fensterleiste Mac (Ampel-Knöpfe mittig) und Windows (eigene Knöpfe, Snap-Layouts), Seitenleiste mit Bereichen und Projekten, Topbar mit Seiten-Tabs, letzter Ort pro Projekt, Übersicht, Papierkorb, Dialoge (Neues Projekt, Umbenennen, Farbe), Kontextmenüs, Tastenkürzel, Menübalken, Sync-Anzeige. Hell und dunkel geprüft (Prüfskript mit eigener Datenbank, ohne Google). Gefunden und behoben: zu breite Knöpfe, breite Bindestriche durch bündige Ziffern. Offen: Anmeldung über die App und Schlüsselbund im Alltag, Windows-Test. | 01.12.2026 |
| 5 Projekte und Aufgaben | Umgesetzt: Aufgabenliste in der Übersicht (neben den Seiten, bei schmalem Fenster darunter) mit Unteraufgaben beliebig tief, Ein- und Ausklappen, Abhaken, Fortschritt (Projekt und Aufgabe), Titel direkt umbenennen, Eintippen mit Enter (bleibt offen für die nächste). Kontextmenü und „…“-Knopf: fällig am, geplant für, Unteraufgabe, Papierkorb. Eigener Kalender-Dialog mit Schnellwahl. Überfälliges rot. Abgabedatum oben rechts in der Übersicht. Aufgaben-Knopf „1/3“ in der Topbar im Arbeitsmodus öffnet das Panel aus Glas (rot bei Überfälligem). Projekte im Kontextmenü nach oben/unten sortieren. Gefunden und behoben: Kalender-Raster ließ Tage aus, Absturz beim Abbau des Aufgaben-Knopfs. Offen: Alltagstest mit echten Uni-Projekten und Ankunft auf dem zweiten Gerät. | 01.12.2026 |
| 6 Text-Seiten | Umgesetzt: Editor-Vergleich (spikes/editor), Entscheidung super_editor (KONZEPT.md, 14), gestaltet komplett aus Erry-Tokens (neue Tokens in STIL.md: Lesebreite, Markierung, Einzug). Eigenes Format `TextDokument` in erry_core, Speichern 0,8 s nach dem Tippen, mit Basis-Fassung: kommt während des Schreibens eine Änderung vom anderen Gerät, entsteht eine Konfliktkopie statt Überschreiben (Hinweis mit „als Seite sichern“). Überschriften, Listen, Checkboxen, Zitat, Trennlinie, fett/kursiv/Links; Kürzel `# `, `- `, `1. `, `[] `, `> `; ⌘Z an. Rechtsklick: Zeile umwandeln oder zur Aufgabe machen (auch ⌘⇧A), verbundene Checkbox hakt die Aufgabe mit ab. Offen: Bilder (kommen mit den Dateien), Rechtschreibprüfung (super_editor_spellcheck), Konfliktkopien endgültig auflösen, Tippgefühl im Alltag. | 01.12.2026 |
| 7 Heute und Kalender | Umgesetzt: Swift-Modul (EventKit) in der App für Mac und iPhone, neu geschrieben; spiegelt die nächsten 8 Wochen in den Sync (nur Geändertes, Entfallenes markiert), auch sofort bei Kalender-Änderungen. Schema 3: Tabelle Termine, Zuordnung von Hand in den Kalender-Regeln (geprüfte Migration). Heute: Überfällig, Heute (Termine und Aufgaben), die nächsten 6 Tage; abhaken direkt dort; Rechtsklick auf Termin ordnet ihn einem Projekt zu. Übersicht: Termine in der Spalte, Regeln-Dialog (Kalender, Stichworte). Topbar im Arbeitsmodus: Termin-Knopf mit Panel. Die Prüffassung liest nie den echten Kalender. Gefunden und behoben: Heute legte bei jedem Zeichnen neue Abfragen an. Offen: Termine in Erry anlegen, Kalender-Zugriff auf dem echten Mac erlauben und im Alltag prüfen, iPhone, Anzeige auf Windows. | 01.12.2026 |
| 8 Suche | Umgesetzt: FTS5-Index (Schema 4, geprüfte Migration mit Aufbau aus dem Bestand) über Projekte, Seiten samt Text und Aufgaben; Trigger halten ihn aktuell, auch bei Sync. Ohne Akzente, Wortanfänge, mehrere Wörter. Gemessen: ein Wort in 2000 Mitschriften unter 1 ms (Ziel < 500 ms). Schnellsuche ⌘K/Strg+K im Glas-Overlay (neuer Token in STIL.md): ohne Eingabe Projekte zum Springen, ↑↓ ⏎ Esc, Fundstelle hervorgehoben; man bleibt am Ort, bis man wählt. Papierkorb: auch einzelne Seiten löschen (Kontextmenü der Seiten-Karte) und wiederherstellen, mit Projekt und Löschdatum. Gefunden und behoben: Wiederherstellen im Papierkorb warf einen Fehler. Offen: Suche in Board-Texten und Dateinamen (kommt mit dem Board). | 01.12.2026 |
| 9 iPhone | Umgesetzt: eigener Rahmen mit schwebender Tab-Leiste aus Glas (Heute, Projekte, Suche), Projekt, Seite und Papierkorb als Ebenen mit „‹“ zurück und Wischen vom Rand. Heute, Übersicht, Aufgaben, Termine, Text-Seiten und Suche sind dieselben Bausteine wie am Mac, mit Touch-Maßen (Zeilen 44, neuer Token in STIL.md), langes Drücken statt Rechtsklick, zwei Seiten-Karten nebeneinander, Text mit iOS-Griffen und Erry-Cursor. Im Simulator selbst geprüft: Projekt anlegen, Aufgabe eintippen, Text schreiben (Großschreibung, Wortvorschläge), Menü, Neustart behält Ort und Daten. Gefunden und behoben: Tastatur verdeckte Dialog-Knöpfe, Menüeinträge waren mittig. Offen: Google-Anmeldung auf dem echten iPhone (der iOS-Zugang in der Google Cloud ist für die Bundle-ID des Spikes angelegt), Kalender auf dem iPhone, Panels als Sheets (bisher nicht nötig, weil Aufgaben und Termine direkt in der Übersicht stehen), Eingang. | 01.12.2026 |
| 10 Auslieferung | Weitgehend fertig: Mac-App „Erry“ in /Applications mit Symbol „Karten“ (STIL.md, 13a; auch iPhone und Windows). Windows: Installationsprogramm (Inno Setup, ohne Adminrechte) aus GitHub Actions, legt die Visual-C++-Laufzeit neben Erry.exe (fehlte auf frischem Windows 11, in Parallels gefunden); startet in Windows 11 (ARM, Parallels). Tägliche Sicherung auf dem Gerät und im Drive (Erry/Sicherungen, je 30), lesbarer Teil mit Markdown; im Papierkorb „Jetzt sichern“ und „Einspielen“ (holt Fehlendes zurück, Neueres bleibt). CI war seit dem Editor-Spike rot (Formatierung, ⌘K-Test auf Linux) und ist wieder grün. Offen: Sicherung ins Drive nach Google-Anmeldung prüfen, Sync Mac ↔ Windows im Alltag, iPhone dauerhaft (Developer Program), 2 Wochen Alltagstest. | 02.12.2026 |
