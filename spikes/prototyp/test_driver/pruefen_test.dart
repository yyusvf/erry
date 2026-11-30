import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

/// Klickt den Prototyp durch und speichert Screenshots.
/// Start: flutter drive -d macos --target=lib/main_pruefen.dart
///        --driver=test_driver/pruefen_test.dart
void main() {
  late FlutterDriver d;
  final ordner = Platform.environment['ERRY_SCREENSHOTS'] ?? 'build/pruefen';
  var nr = 0;

  Future<void> bild(String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final png = await d.screenshot();
    nr++;
    File('$ordner/${nr.toString().padLeft(2, '0')}_$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png);
  }

  setUpAll(() async => d = await FlutterDriver.connect());
  tearDownAll(() async => d.close());

  test('Durchgang', () async {
    await bild('start');

    await d.tap(find.text('1/4'));
    await bild('aufgaben_panel');
    await d.tap(find.text('1/4'));

    await d.tap(find.byValueKey('knopf:Notiz'));
    await d.tap(find.byValueKey('knopf:Einstellungen'));
    await bild('notiz_und_einstellungen');
    await d.tap(find.byValueKey('knopf:Einstellungen'));

    await d.tap(find.text('Grundriss'));
    await bild('grundriss_leer');

    await d.tap(find.text('Recherche'));
    await d.tap(find.text('Recherche'));
    await bild('text_seite');

    await d.tap(
      find.descendant(
        of: find.byType('_Topbar'),
        matching: find.text('Entwerfen 3'),
      ),
    );
    await bild('uebersicht');

    await d.tap(find.byValueKey('knopf:Seitenleiste'));
    await bild('seitenleiste_zu');
    await d.tap(find.byValueKey('knopf:Seitenleiste'));

    await d.tap(find.text('Neues Projekt'));
    await bild('dialog');
    await d.enterText('Entwerfen 4');
    await d.tap(find.text('Text'));
    await d.tap(find.text('Anlegen'));
    await bild('neues_projekt');

    await d.tap(find.text('Gym'));
    await bild('gym');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
