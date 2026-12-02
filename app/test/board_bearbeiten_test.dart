import 'dart:math' as math;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Auswählen, Verschieben, Größe, Drehen, Lasso, Löschen, '
      'Duplizieren, nach vorne – alles mit Rückgängig', (t) async {
    final (daten, nav) = await starten(t);
    Future<T> db<T>(Future<T> Function() f) async {
      final r = await t.runAsync(f);
      await t.pump();
      return r as T;
    }

    Future<void> ruhe() async {
      for (var i = 0; i < 3; i++) {
        await warten(t);
      }
    }

    final b = await db(() => daten.neuerBereich('Uni'));
    final p = await db(() => daten.neuesProjekt(b.id, 'Entwerfen'));
    final s = await db(() => daten.neueSeite(p.id, SeitenArt.board, 'Board'));
    BoardElement notiz(String id, double x, String r) => BoardElement(
      id: id,
      seiteId: s.id,
      art: ElementArt.notiz,
      x: x,
      y: 0,
      breite: 200,
      hoehe: 200,
      reihenfolge: r,
      inhalt: id,
    );
    await db(
      () => daten.boardAnwenden(
        BoardOperation.anlegen([
          notiz('a', 0, 'a'),
          notiz('b', 400, 'b'),
        ], jetzt: DateTime.now()),
      ),
    );
    nav.seiteOeffnen(p.id, s.id);
    await ruhe();

    final ansicht = find.byType(BoardAnsicht);
    final k = t.widget<BoardAnsicht>(ansicht).kamera;
    final ursprung = t.getTopLeft(ansicht);
    Offset bild(Offset welt) => ursprung + k.weltZuBild(welt);
    Future<BoardElement> el(String id) async =>
        (await db(() => daten.elemente(s.id).first))
            .firstWhere((e) => e.id == id);
    Future<void> taste(
      LogicalKeyboardKey k, {
      bool cmd = false,
      bool shift = false,
    }) async {
      if (cmd) await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      if (shift) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(k);
      if (shift) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      if (cmd) await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await ruhe();
    }

    Future<void> ziehen(Offset vonWelt, Offset nachWelt) async {
      final g = await t.startGesture(
        bild(vonWelt),
        kind: PointerDeviceKind.mouse,
      );
      await g.moveTo(bild(Offset.lerp(vonWelt, nachWelt, 0.5)!));
      await g.moveTo(bild(nachWelt));
      await g.up();
      await ruhe();
    }

    // Verschieben: a um 50 nach rechts ziehen.
    await ziehen(const Offset(100, 100), const Offset(150, 130));
    expect((await el('a')).x, closeTo(50, 0.5));
    expect((await el('a')).y, closeTo(30, 0.5));

    // Größe: rechter unterer Griff von a (250, 230) nach (350, 330).
    await ziehen(const Offset(250, 230), const Offset(350, 330));
    expect((await el('a')).breite, closeTo(300, 0.5));

    // Drehen: Griff 20 Bildschirmpunkte über der Mitte der Oberkante.
    final a = await el('a');
    final obenMitte = Offset(a.x + a.breite / 2, a.y);
    final dreh = obenMitte - Offset(0, 20 / k.zoom);
    final mitte = a.mitte;
    final ziel = mitte + const Offset(1, 0) * (mitte - dreh).distance;
    await ziehen(dreh, ziel);
    expect((await el('a')).drehung, closeTo(math.pi / 2, 0.05));

    // Rückgängig: Drehung weg, dann Größe weg.
    await taste(LogicalKeyboardKey.keyZ, cmd: true);
    expect((await el('a')).drehung, 0);
    await taste(LogicalKeyboardKey.keyZ, cmd: true);
    expect((await el('a')).breite, closeTo(200, 0.5));

    // Lasso über beide, dann löschen und zurückholen.
    await ziehen(const Offset(-100, -100), const Offset(700, 400));
    await taste(LogicalKeyboardKey.backspace);
    expect(await db(() => daten.elemente(s.id).first), isEmpty);
    await taste(LogicalKeyboardKey.keyZ, cmd: true);
    expect(await db(() => daten.elemente(s.id).first), hasLength(2));

    // b anklicken, duplizieren, nach hinten.
    await t.tapAt(bild(const Offset(500, 100)), kind: PointerDeviceKind.mouse);
    await ruhe();
    await taste(LogicalKeyboardKey.keyD, cmd: true);
    var liste = await db(() => daten.elemente(s.id).first);
    expect(liste, hasLength(3));
    expect(liste.last.inhalt, 'b'); // Kopie liegt oben
    expect(liste.last.x, 416);
    await taste(LogicalKeyboardKey.keyB, cmd: true, shift: true);
    liste = await db(() => daten.elemente(s.id).first);
    expect(liste.first.x, 416); // Kopie jetzt ganz hinten

    // Pfeiltaste schubst die Auswahl.
    await taste(LogicalKeyboardKey.arrowRight, shift: true);
    expect((await db(() => daten.elemente(s.id).first)).first.x, 426);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
