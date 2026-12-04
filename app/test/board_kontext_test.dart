import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Kontextmenü, Zoom-Menü und gemerkte Ansicht', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    final zweite = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Zwei'),
    ))!;
    await t.runAsync(
      () => daten.boardAnwenden(
        BoardOperation.anlegen([
          BoardElement(
            id: 'n1',
            seiteId: s.id,
            art: ElementArt.notiz,
            x: 0,
            y: 0,
            breite: 200,
            hoehe: 200,
            reihenfolge: 'a',
            inhalt: 'Licht',
          ),
        ], jetzt: DateTime.now()),
      ),
    );
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    final ansicht = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    final kamera = ansicht.widget.kamera;
    Offset aufDemBildschirm(Offset welt) =>
        t.getTopLeft(find.byType(BoardAnsicht)) + kamera.weltZuBild(welt);

    Future<BoardElement> element() async =>
        (await t.runAsync(() => daten.elemente(s.id).first))!.single;

    // Rechtsklick auf die Notiz: ausgewählt, Menü mit Kürzeln.
    await t.tapAt(
      aufDemBildschirm(const Offset(100, 100)),
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    expect(ansicht.widget.auswahl!.ids, {'n1'});
    expect(find.text('Duplizieren'), findsOneWidget);
    expect(find.text('⌘D'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('knopf:menue:Sperren')));
    await warten(t);
    expect((await element()).stil['gesperrt'], true);

    // Gesperrt: Entsperren statt Papierkorb.
    await t.tapAt(
      aufDemBildschirm(const Offset(100, 100)),
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    expect(find.text('In den Papierkorb'), findsNothing);
    await t.tap(find.byKey(const ValueKey('knopf:menue:Entsperren')));
    await warten(t);
    expect((await element()).stil.containsKey('gesperrt'), isFalse);

    // Rechtsklick auf freie Fläche: Auswahl weg, Board-Menü.
    await t.tapAt(
      t.getTopLeft(find.byType(BoardAnsicht)) + const Offset(30, 30),
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    expect(ansicht.widget.auswahl!.ids, isEmpty);
    await t.tap(find.byKey(const ValueKey('knopf:menue:Alles auswählen')));
    await warten(t);
    expect(ansicht.widget.auswahl!.ids, {'n1'});

    // Zoom-Anzeige in der Palette: Menü, 100 %.
    await t.tap(find.byKey(const ValueKey('knopf:zoom')));
    await warten(t);
    await t.tap(find.byKey(const ValueKey('knopf:menue:100 %')));
    await warten(t);
    expect(kamera.zoom, 1);
    expect(find.text('100 %'), findsOneWidget);

    // Ansicht merken: verschieben, Seite wechseln, zurück.
    kamera.setzen(kamera.pan + const Offset(-300, -120), 1.5);
    final mitte = kamera.bildZuWelt(
      t.getSize(find.byType(BoardAnsicht)).center(Offset.zero),
    );
    await t.pump(const Duration(milliseconds: 500));
    await warten(t);
    nav.seiteOeffnen(p.id, zweite.id);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    final neu = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    final k = neu.widget.kamera;
    expect(k.zoom, closeTo(1.5, 0.001));
    final m = k.bildZuWelt(
      t.getSize(find.byType(BoardAnsicht)).center(Offset.zero),
    );
    expect((m - mitte).distance, lessThan(1));

    await beenden(t, daten);
  });
}
