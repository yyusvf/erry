import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'engine_test.dart' show el;

void main() {
  test('Kante rastet an Nachbarn ein, mit Hilfslinie', () {
    const bewegt = Rect.fromLTWH(103, 300, 50, 50);
    final e = einrastenAn(
      bewegt: bewegt,
      xs: [bewegt.left, bewegt.center.dx, bewegt.right],
      ys: [bewegt.top, bewegt.center.dy, bewegt.bottom],
      andere: const [Rect.fromLTWH(100, 0, 80, 40)],
      fang: 6,
    );
    expect(e.versatz, const Offset(-3, 0));
    expect(e.linien, hasLength(1));
    expect(e.linien.single.$1.dx, 100);
  });

  test('Außerhalb des Fangbereichs rastet nichts ein', () {
    const bewegt = Rect.fromLTWH(120, 300, 50, 50);
    final e = einrastenAn(
      bewegt: bewegt,
      xs: [bewegt.left],
      ys: [bewegt.top],
      andere: const [Rect.fromLTWH(100, 0, 10, 10)],
      fang: 6,
    );
    expect(e.versatz, Offset.zero);
    expect(e.linien, isEmpty);
  });

  test('Mittig zwischen zwei Nachbarn mit gleichen Abständen', () {
    // A 0–100, B 300–400; bewegt 50 breit bei 148 → Mitte wäre 175.
    const bewegt = Rect.fromLTWH(172, 0, 50, 50);
    final e = einrastenAn(
      bewegt: bewegt,
      xs: const [],
      ys: const [],
      andere: const [
        Rect.fromLTWH(0, 0, 100, 50),
        Rect.fromLTWH(300, 0, 100, 50),
      ],
      fang: 6,
      abstaende: true,
    );
    expect(e.versatz.dx, closeTo(3, 0.001));
    expect(e.masse, hasLength(2));
    expect(e.masse.first.wert, closeTo(75, 0.001));
  });

  test('Ausrichten und Verteilen', () {
    final s = Szene()
      ..aktualisieren([
        el('a', 0, 0, b: 50),
        el('b', 100, 40, b: 50, reihe: 'b'),
        el('c', 400, 10, b: 50, reihe: 'c'),
      ]);
    final links = BoardBefehle.anordnen(s, {'a', 'b', 'c'}, Anordnen.links)!;
    expect(
      {for (final a in links.aenderungen) a.id: a.nachher['x']},
      {'b': 0.0, 'c': 0.0},
    );
    final unten = BoardBefehle.anordnen(s, {'a', 'b'}, Anordnen.unten)!;
    expect(unten.aenderungen.single.nachher['y'], 40.0);
    final verteilt = BoardBefehle.anordnen(
      s,
      {'a', 'b', 'c'},
      Anordnen.verteilenWaagrecht,
    )!;
    // Umriss 0–450, Breiten 150 → Lücke 150: b landet bei 200.
    expect(verteilt.aenderungen.single.id, 'b');
    expect(verteilt.aenderungen.single.nachher['x'], 200.0);
    expect(BoardBefehle.anordnen(s, {'a'}, Anordnen.links), isNull);
  });

  test('Ziehen rastet ein, ⌘ schaltet es aus', () {
    final s = Szene()
      ..aktualisieren([el('a', 100, 0), el('b', 203, 200, reihe: 'b')]);
    final a = Auswahl();
    final k = Kamera();
    final b = AuswahlBedienung(s, a, k)
      ..druck(const Offset(250, 220), umschalt: false)
      ..bewegung(const Offset(251, 221), umschalt: false);
    expect(s.element('b')!.x, 200);
    expect(a.eingerastet.linien, isNotEmpty);
    b.bewegung(const Offset(251, 221), umschalt: false, einrasten: false);
    expect(s.element('b')!.x, 204);
    b.los(bewegt: true);
    expect(a.eingerastet.linien, isEmpty);
  });
}
