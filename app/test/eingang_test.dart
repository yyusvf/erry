import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Eingang (PHASE-3.md, Schritt 3): Ansicht, Spalte, Einsortieren mit ⌘Z.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Eingang: Karten, Spalte, aufs Board ziehen, Rückgängig', (
    t,
  ) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    await t.runAsync(() async {
      await daten.eingangHinzufuegen(
        art: EingangArt.datei,
        inhalt: 'Grundriss.dwg',
        datei: await daten.dateiAblegen(
          Uint8List.fromList(List.filled(3000, 1)),
          'dwg',
        ),
        angaben: {'bytes': 3000},
      );
    });
    // Zwischen zwei Schreibvorgängen die Oberfläche nachziehen lassen:
    // Sonst warten ihre Abfragen in der Test-Zeit auf die Datenbank.
    await warten(t);
    await t.runAsync(() async {
      await daten.eingangHinzufuegen(
        art: EingangArt.link,
        inhalt: 'https://www.archdaily.com/1/haus',
        angaben: {'titel': 'Haus am See', 'linkStand': 'fertig'},
      );
    });

    // Seitenleiste: Eingang mit Zahl; Ansicht mit beiden Karten.
    await warten(t);
    expect(find.byKey(const ValueKey('eintrag:Eingang')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('eintrag:Eingang')));
    await warten(t);
    expect(find.byKey(const ValueKey('eingang:Grundriss.dwg')), findsOneWidget);
    expect(find.text('Haus am See'), findsOneWidget);
    expect(find.text('archdaily.com'), findsWidgets);
    expect(find.text('2,9 KB'), findsOneWidget);
    expect(t.takeException(), isNull);

    // Board öffnen, Spalte einblenden, Link-Karte aufs Board ziehen.
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    nav.eingangSpalteUmschalten();
    await warten(t);
    expect(find.byKey(const ValueKey('eingang-spalte')), findsOneWidget);
    final karte = find.byKey(
      const ValueKey('eingang:https://www.archdaily.com/1/haus'),
    );
    final ziel = t.getCenter(find.byType(BoardAnsicht));
    final g = await t.startGesture(t.getCenter(karte));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveTo(ziel, timeStamp: const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveTo(ziel + const Offset(5, 5));
    await t.pump();
    await g.up();
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }

    Future<List<BoardElement>> elemente() async =>
        (await t.runAsync(() => daten.elemente(s.id).first))!;
    Future<List<EingangEintrag>> eingang() async =>
        (await t.runAsync(() => daten.eingang().first))!;
    final neu = await elemente();
    expect(neu, hasLength(1));
    expect(neu.single.art, ElementArt.link);
    expect(neu.single.stil['titel'], 'Haus am See');
    expect(await eingang(), hasLength(1));

    // ⌘Z: Element weg, Eintrag wieder im Eingang.
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    expect(await elemente(), isEmpty);
    expect(await eingang(), hasLength(2));

    await beenden(t, daten);
  });
}
