import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/board/datei_dienst.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Datei-Karten (PHASE-3.md, Schritt 1).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  BoardElement karte(String inhalt, String? datei) => BoardElement(
    id: 'd1',
    seiteId: 's',
    art: ElementArt.datei,
    x: 0,
    y: 0,
    breite: 240,
    hoehe: 200,
    reihenfolge: 'a',
    inhalt: inhalt,
    datei: datei,
  );

  test('Name zum Öffnen: ohne Pfadzeichen, mit Endung', () {
    expect(
      DateiDienst.anzeigeName(karte('Grundriss EG.dwg', 'ab12.dwg')),
      'Grundriss EG.dwg',
    );
    expect(DateiDienst.anzeigeName(karte('Plan', 'ab12.dwg')), 'Plan.dwg');
    expect(
      DateiDienst.anzeigeName(karte('a/b:c.txt', 'ab12.txt')),
      'a_b_c.txt',
    );
    expect(DateiDienst.anzeigeName(karte('  ', 'ab12.zip')), 'Datei.zip');
  });

  testWidgets('Datei-Karte: gezeichnet, Panel und Menü', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    await t.runAsync(() async {
      final datei = await daten.dateiAblegen(
        Uint8List.fromList(List.filled(2400, 7)),
        'dwg',
      );
      await daten.boardAnwenden(
        BoardOperation.anlegen([
          BoardElement(
            id: 'd1',
            seiteId: s.id,
            art: ElementArt.datei,
            x: 0,
            y: 0,
            breite: 240,
            hoehe: 200,
            reihenfolge: 'a',
            inhalt: 'Grundriss EG.dwg',
            datei: datei,
            stil: const {'bytes': 2400},
          ),
        ], jetzt: DateTime.now()),
      );
    });
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    expect(t.takeException(), isNull);
    final ansicht = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    final kamera = ansicht.widget.kamera;
    final punkt =
        t.getTopLeft(find.byType(BoardAnsicht)) +
        kamera.weltZuBild(const Offset(120, 100));

    // Rechtsklick: ausgewählt, Panel heißt „Datei“, Menü bietet Öffnen.
    await t.tapAt(
      punkt,
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    expect(ansicht.widget.auswahl!.ids, {'d1'});
    expect(find.byKey(const ValueKey('knopf:menue:Öffnen')), findsOneWidget);
    expect(find.text('Text bearbeiten'), findsNothing);
    expect(find.text('Datei'), findsWidgets);
    expect(find.byKey(const ValueKey('knopf:menue:Vorschau')), findsOneWidget);

    // Vorschau aus dem Menü: in Erry, mit „Öffnen“; Escape schließt.
    await t.tap(find.byKey(const ValueKey('knopf:menue:Vorschau')));
    await warten(t);
    expect(find.byKey(const ValueKey('vorschau')), findsOneWidget);
    expect(find.text('Grundriss EG.dwg'), findsWidgets);
    expect(find.byKey(const ValueKey('vorschau:oeffnen')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await warten(t);
    expect(find.byKey(const ValueKey('vorschau')), findsNothing);

    await beenden(t, daten);
  });
}
