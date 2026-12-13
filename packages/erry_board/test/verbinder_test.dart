import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'engine_test.dart' show el;
import 'gruppen_test.dart' show anwenden;

BoardElement linie(
  String id,
  Offset a,
  Offset b, [
  Map<String, Object?> s = const {},
]) => BoardElement(
  id: id,
  seiteId: 's',
  art: ElementArt.form,
  x: a.dx,
  y: a.dy,
  breite: b.dx - a.dx,
  hoehe: b.dy - a.dy,
  reihenfolge: 'z',
  inhalt: 'linie',
  stil: s,
);

void main() {
  late Szene s;
  late List<BoardElement> liste;
  void stand(List<BoardElement> l) {
    liste = l;
    s.aktualisieren(l);
  }

  void tun(BoardOperation op) => stand(anwenden(liste, op));

  setUp(() {
    s = Szene();
    // Zwei Kästen nebeneinander: A (0..100, 0..50), B (300..400, 0..50).
    stand([el('a', 0, 0), el('b', 300, 0)]);
  });

  test('Anker: Kantenmitte, wenn nah daran, sonst Mitte', () {
    const r = Rect.fromLTWH(0, 0, 90, 90);
    expect(Verbinder.ankerFuer(r, const Offset(45, 45)), 'mitte');
    expect(Verbinder.ankerFuer(r, const Offset(2, 40)), 'links');
    expect(Verbinder.ankerFuer(r, const Offset(45, 88)), 'unten');
    expect(Verbinder.ankerFuer(r, const Offset(10, 80)), 'mitte');
  });

  test('Verbinder endet an den Kanten und wandert mit', () {
    stand([
      ...liste,
      linie('l', const Offset(50, 25), const Offset(350, 25), {
        'von': 'a',
        'bis': 'b',
        'ende': 'pfeil',
      }),
    ]);
    var l = s.element('l')!;
    expect(l.rechteck.topLeft, const Offset(100, 25));
    expect(l.rechteck.bottomRight, const Offset(300, 25));

    // B nach unten schieben: Die Linie folgt, ohne gespeichert zu werden.
    tun(
      BoardOperation.aendern('x', [s.gespeichert('b')!], (_) => {'y': 200.0}),
    );
    l = s.element('l')!;
    expect(l.rechteck.topLeft.dy, greaterThan(25));
    expect(l.rechteck.bottomRight.dy, lessThan(225));
    expect(s.gespeichert('l')!.y, 25);

    // Rechtwinklig: ein Knick in der Mitte, waagrecht zuerst.
    stand([
      for (final e in liste)
        e.id == 'l'
            ? BoardElement.ausFeldern('l', {
                ...e.felder,
                's.vonAnker': 'rechts',
                's.bisAnker': 'links',
                's.verlauf': 'winkel',
              })
            : e,
    ]);
    final pk = Verbinder.punkte(s.element('l')!);
    expect(pk, hasLength(4));
    expect(pk.first, const Offset(100, 25));
    expect(pk.last, const Offset(300, 225));
    expect(pk[1].dy, 25);
    expect(pk[2].dy, 225);
    // Treffer auf dem Knick, nicht auf der Diagonale.
    expect(s.element('l')!.enthaelt(const Offset(200, 120)), isTrue);
    expect(s.element('l')!.enthaelt(const Offset(150, 75)), isFalse);
  });

  test('Andocken über einem Element, Lösen im Leeren', () {
    final l = linie('l', const Offset(50, 25), const Offset(200, 25));
    expect(Verbinder.andocken(s, l, const Offset(350, 25), anfang: false), {
      's.bis': 'b',
      's.bisAnker': 'mitte',
    });
    expect(Verbinder.andocken(s, l, const Offset(200, 300), anfang: false), {
      's.bis': null,
      's.bisAnker': null,
    });
  });

  test('Kopien hängen an den kopierten Elementen', () {
    stand([
      ...liste,
      linie('l', Offset.zero, const Offset(10, 10), {'von': 'a', 'bis': 'b'}),
    ]);
    final (op, _) = BoardBefehle.duplizieren(s, {'a', 'b', 'l'}, seiteId: 's');
    tun(op);
    final kopie = liste.firstWhere((e) => e.istLinie && e.id != 'l');
    expect(kopie.stil['von'], isNot('a'));
    expect(liste.any((e) => e.id == kopie.stil['von']), isTrue);
  });
}
