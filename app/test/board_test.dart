import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Das Textfeld auf dem Board (das Panel daneben hat eigene Felder).
final boardText = find.descendant(
  of: find.byType(BoardAnsicht),
  matching: find.byType(EditableText),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Board: Notiz anlegen und beschriften, Rückgängig, Formen '
      'aufziehen, Doppelklick für Text', (t) async {
    final (daten, nav) = await starten(t);
    Future<T> db<T>(Future<T> Function() f) async {
      final r = await t.runAsync(f);
      await t.pump();
      return r as T;
    }

    final b = await db(() => daten.neuerBereich('Uni'));
    final p = await db(() => daten.neuesProjekt(b.id, 'Entwerfen'));
    final s = await db(() => daten.neueSeite(p.id, SeitenArt.board, 'Board'));
    nav.seiteOeffnen(p.id, s.id);
    await warten(t);
    await warten(t);
    Future<List<BoardElement>> elemente() =>
        db(() => daten.elemente(s.id).first);
    Future<void> ruhe() async {
      for (var i = 0; i < 3; i++) {
        await warten(t);
      }
    }

    // Leeres Board: Ursprung liegt mittig. Notiz-Werkzeug, Klick.
    await t.tap(find.byKey(const ValueKey('knopf:Notiz (N)')));
    await t.pump();
    final mitte = t.getCenter(find.byType(BoardAnsicht));
    await t.tapAt(mitte, kind: PointerDeviceKind.mouse);
    await ruhe();
    var liste = await elemente();
    expect(liste.single.art, ElementArt.notiz);
    expect(liste.single.breite, 200);

    // Das Textfeld ist offen: tippen, daneben klicken.
    expect(boardText, findsOneWidget);
    await t.enterText(boardText, 'Licht indirekt');
    await t.tapAt(
      mitte + const Offset(400, 250),
      kind: PointerDeviceKind.mouse,
    );
    await ruhe();
    expect(boardText, findsNothing);
    liste = await elemente();
    expect(liste.single.inhalt, 'Licht indirekt');

    // ⌘Z nimmt den Text zurück, ⌘⇧Z bringt ihn wieder.
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await ruhe();
    expect((await elemente()).single.inhalt, '');
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await ruhe();
    expect((await elemente()).single.inhalt, 'Licht indirekt');

    // Rechteck per Taste R aufziehen.
    await t.sendKeyEvent(LogicalKeyboardKey.keyR);
    await t.pump();
    await t.dragFrom(
      mitte + const Offset(-300, -200),
      const Offset(120, 80),
      kind: PointerDeviceKind.mouse,
    );
    await ruhe();
    final rechteck = (await elemente()).firstWhere(
      (e) => e.inhalt == 'rechteck',
    );
    expect(rechteck.breite, closeTo(120, 1));
    expect(rechteck.hoehe, closeTo(80, 1));

    // Linie nach links oben aufziehen.
    await t.tap(find.byKey(const ValueKey('knopf:Linie (L)')));
    await t.pump();
    await t.dragFrom(
      mitte + const Offset(300, 200),
      const Offset(-100, -50),
      kind: PointerDeviceKind.mouse,
    );
    await ruhe();
    final linie = (await elemente()).firstWhere((e) => e.inhalt == 'linie');
    expect(linie.breite, closeTo(-100, 1));

    // Doppelklick auf freie Fläche: neuer Text, sofort im Textfeld.
    final frei = mitte + const Offset(-300, 150);
    await t.tapAt(frei, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 100));
    await t.tapAt(frei, kind: PointerDeviceKind.mouse);
    await ruhe();
    expect(boardText, findsOneWidget);
    await t.enterText(boardText, 'Lobby');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await ruhe();
    expect(
      (await elemente()).where((e) => e.art == ElementArt.text).single.inhalt,
      'Lobby',
    );
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
