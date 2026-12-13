# Erry

Persönliche App (Mac, Windows, iPhone) für Uni, eigene Projekte und Alltag. Das Board ist der Kern.

**Das Konzept steht in [docs/KONZEPT.md](docs/KONZEPT.md), der visuelle Stil in [docs/STIL.md](docs/STIL.md). Beide sind verbindlich.** Vor größeren Änderungen lesen. Wenn sich eine Entscheidung ändert, dort anpassen und im Entscheidungsprotokoll (Abschnitt 14) vermerken. Den aktuellen Stand zeigt der Kopf des Dokuments. Der laufende Arbeitsplan steht in [docs/PHASE-4.md](docs/PHASE-4.md): Schritte der Reihe nach abarbeiten, Ergebnisse dort eintragen. Phase 3 samt Feedback-Runde 1 ist in [docs/PHASE-3.md](docs/PHASE-3.md) dokumentiert; ihre offenen Alltags- und Windows-Tests dort nachtragen. Phase 2 ist in [docs/PHASE-2.md](docs/PHASE-2.md) dokumentiert; ihr Schritt 9 (iPhone) ist in Phase 3, Schritt 7 eingeplant, Windows und Alltagstest laufen parallel. Phase 1 ist in [docs/PHASE-1.md](docs/PHASE-1.md) dokumentiert. Phase 0 ist in [docs/PHASE-0.md](docs/PHASE-0.md) ausgewertet; ihre offenen Tests dort nachtragen. Code aus `spikes/` nie in die eigentlichen Pakete kopieren, sondern sauber neu schreiben.

## Zusammenarbeit

- Mit dem Nutzer auf Deutsch kommunizieren.
- Der Nutzer denkt stark in App-Konzepten und visuell, ist aber kein erfahrener Entwickler. Entscheidungen verständlich begründen, Fachbegriffe erklären und ehrlich auf Widersprüche hinweisen.
- Bei Fragen zu Oberfläche und Struktur Skizzen zeigen statt nur zu beschreiben.
- Claude schreibt den Code, der Nutzer testet im Alltag.

## Leitplanken

- Die Begriffsliste ist fest (KONZEPT.md, Abschnitt 4). Neue Konzepte oder Features nur nach Rücksprache. Erry soll produktiv machen und kein Bastelprojekt werden.
- Viele Optionen beim Gestalten (Board), wenige beim Organisieren.
- Local-first. Keine Lösungen mit laufenden Serverkosten: Sync und Dateien laufen über das eigene Google Drive.
- Mac und Windows haben denselben eigenen Look. Keine Nachbauten der Apple-Optik. Farben, Materialien, Radien, Schrift und Bewegung kommen ausschließlich aus den Tokens in docs/STIL.md, keine Werte im Code erfinden.
- Die Board-Leistung wird am Stress-Board gemessen (KONZEPT.md, Abschnitt 6).
- Daten nie endgültig löschen: Papierkorb und Konfliktkopien statt stillem Überschreiben.
- Die Oberfläche greift nie direkt auf die Datenbank zu, nur über `ErryDaten` (packages/erry_data). Dort hängt später auch der Sync dran.
- Datenbank-Schema ändern: `schemaVersion` erhöhen, Migrationsschritt schreiben, dann in packages/erry_data `dart run build_runner build` und `dart run drift_dev make-migrations`. Die erzeugten Prüfungen müssen grün sein, bevor etwas ausgeliefert wird.

## App selbst prüfen

- Der Dart- und Flutter-MCP-Server ist in `.mcp.json` angemeldet. Damit Apps selbst starten, Oberfläche auslesen, Screenshots machen und bedienen – ohne den Bildschirm des Nutzers zu übernehmen.
- Zum Bedienen die App mit Steuerungszugang starten: Prototyp mit `lib/main_pruefen.dart` (Flutter Driver). Die normale `lib/main.dart` hat diesen Zugang nicht.
- Ohne MCP-Server geht es auch direkt: `flutter drive -d macos --target=lib/main_pruefen.dart --driver=test_driver/pruefen_test.dart` im Ordner `spikes/prototyp`. Das Skript klickt alles durch und legt Screenshots in `build/pruefen` (oder in `$ERRY_SCREENSHOTS`).
- Die wichtigsten Screenshots dem Nutzer immer direkt im Chat zeigen (SendUserFile), nicht nur selbst ansehen.
- Mac-App bauen und installieren nur mit `tools/mac_installieren.sh` (mit Google-Zugangsdaten; ohne sie synchronisiert der Mac nicht).
- Vor jeder Übergabe an den Nutzer selbst durchklicken und Fehler beheben. Das „Gefühl“ (Trackpad, Weichheit) beurteilt der Nutzer.
