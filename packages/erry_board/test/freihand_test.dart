import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter_test/flutter_test.dart';

BoardElement strich(String id, List<Offset> welt) {
  final (r, werte) = Freihand.aus(welt, 0.5);
  return BoardElement(
    id: id,
    seiteId: 's',
    art: ElementArt.freihand,
    x: r.left,
    y: r.top,
    breite: r.width,
    hoehe: r.height,
    reihenfolge: 'a',
    stil: {'punkte': werte},
  );
}

void main() {
  test('Vereinfachen lässt fast gerade Punkte weg', () {
    final p = [
      for (var i = 0; i <= 100; i++) Offset(i.toDouble(), 0.1 * (i % 2)),
    ];
    expect(Freihand.vereinfachen(p, 0.5), [p.first, p.last]);
    final ecke = [
      for (var i = 0; i <= 50; i++) Offset(i.toDouble(), 0),
      for (var i = 1; i <= 50; i++) Offset(50, i.toDouble()),
    ];
    expect(Freihand.vereinfachen(ecke, 0.5), hasLength(3));
  });

  test('Strich liegt im Rechteck und geht beim Skalieren mit', () {
    final welle = [
      for (var i = 0; i <= 60; i++)
        Offset(100 + i * 2, 50 + 20 * math.sin(i / 6)),
    ];
    final e = strich('w', welle);
    expect(e.rechteck.left, closeTo(100, 0.01));
    expect(e.rechteck.right, closeTo(220, 0.01));
    final p = Freihand.punkte(e);
    expect(p.first.dx, closeTo(100, 0.05));
    expect(p.last.dx, closeTo(220, 0.05));

    // Doppelt so breit: der Strich auch.
    final breit = BoardElement.ausFeldern('w', {
      ...e.felder,
      'breite': e.breite * 2,
    });
    expect(Freihand.punkte(breit).last.dx, closeTo(340, 0.1));

    // Treffer nur auf dem Strich, nicht in der leeren Ecke des Rechtecks.
    final s = Szene()..aktualisieren([e]);
    expect(s.amPunkt(welle[30]), isNotNull);
    expect(s.amPunkt(Offset(e.rechteck.left + 1, e.rechteck.top + 1)), isNull);
  });

  test('Gerader Strich und Tupfer haben eine Fläche', () {
    final g = strich('g', [const Offset(0, 10), const Offset(50, 10)]);
    expect(g.hoehe, 1);
    expect(Freihand.punkte(g).first.dy, closeTo(10, 0.01));
    final t = strich('t', [const Offset(5, 5)]);
    expect(Freihand.punkte(t), hasLength(1));
  });
}
