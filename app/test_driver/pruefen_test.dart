import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

/// Klickt die App durch und speichert Screenshots.
/// Start (im Ordner app):
///   flutter drive -d macos --target=lib/main_pruefen.dart
///     --driver=test_driver/pruefen_test.dart
/// Dunkel: zusätzlich --dart-define=ERRY_DUNKEL=true
void main() {
  late FlutterDriver d;
  final ordner = Platform.environment['ERRY_SCREENSHOTS'] ?? 'build/pruefen';
  var nr = 0;

  Future<void> bild(String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final png = await d.screenshot();
    nr++;
    File('$ordner/${nr.toString().padLeft(2, '0')}_$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png);
  }

  setUpAll(() async {
    d = await FlutterDriver.connect();
    // Warten, bis die App ihre Oberfläche aufgebaut hat.
    for (var i = 0; i < 60; i++) {
      try {
        await d.runUnsynchronized(
          () => d.waitFor(
            find.byValueKey('eintrag:Heute'),
            timeout: const Duration(seconds: 1),
          ),
        );
        return;
      } on DriverError {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  });
  tearDownAll(() async => d.close());

  // Ohne Bild-Synchronisierung: Liegt das Fenster im Hintergrund, zeichnet
  // macOS keine Bilder, und der Treiber würde ewig auf eines warten.
  test(
    'Durchgang',
    () => d.runUnsynchronized(() async {
      await bild('heute');

      await d.tap(find.byValueKey('eintrag:Neues Projekt'));
      await d.tap(find.byValueKey('feld:Name'));
      await d.enterText('Entwerfen 3');
      await d.tap(find.text('+ Neuer Bereich'));
      await d.tap(find.byValueKey('feld:Bereich'));
      await d.enterText('Uni');
      await bild('dialog');
      await d.tap(find.byValueKey('knopf:Anlegen'));
      await bild('uebersicht');

      // Aufgaben eintippen (Enter legt an und bleibt offen).
      await d.tap(find.byValueKey('knopf:+ Aufgabe'));
      for (final a in ['Grundriss 1:50', 'Collage', 'Modell bauen']) {
        await d.tap(find.byValueKey('feld:Aufgabe'));
        await d.enterText(a);
        await d.sendTextInputAction(TextInputAction.done);
      }
      await d.sendTextInputAction(TextInputAction.done); // leer = schließen
      await d.tap(find.byValueKey('haken:Collage'));
      // Titel antippen = direkt umbenennen.
      await d.tap(find.byValueKey('aufgabe:Grundriss 1:50'));
      await d.tap(find.byValueKey('feld:Titel'));
      await d.enterText('Grundriss 1:50 zeichnen');
      await d.sendTextInputAction(TextInputAction.done);
      // Abgabe festlegen.
      await d.tap(find.byValueKey('knopf:Abgabe'));
      await bild('kalender');
      await d.tap(find.byValueKey('knopf:Morgen'));
      await bild('uebersicht_aufgaben');

      await d.tap(find.byValueKey('knopf:Neuer Text'));
      await d.tap(find.byValueKey('knopf:Aufgaben'));
      await bild('aufgaben_panel');
      await d.tap(find.byValueKey('aufgaben-schliessen'));
      await bild('text_seite_leer');
      await d.tap(find.byValueKey('text-editor'));
      await d.enterText('Vorlesung Baukonstruktion');
      await bild('text_seite_getippt');
      await d.tap(find.byValueKey('knopf:zur Übersicht'));

      await d.tap(find.byValueKey('eintrag:Neues Projekt'));
      await d.tap(find.byValueKey('feld:Name'));
      await d.enterText('Gym');
      await d.tap(find.text('+ Neuer Bereich'));
      await d.tap(find.byValueKey('feld:Bereich'));
      await d.enterText('Leben');
      await d.tap(find.text('Text'));
      await d.tap(find.byValueKey('knopf:Anlegen'));
      await bild('zweites_projekt');

      await d.tap(find.byValueKey('knopf:Seitenleiste'));
      await bild('seitenleiste_zu');
      await d.tap(find.byValueKey('knopf:Seitenleiste'));

      await d.tap(find.byValueKey('eintrag:Papierkorb'));
      await bild('papierkorb');
      await d.tap(find.byValueKey('eintrag:Heute'));
    }),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
