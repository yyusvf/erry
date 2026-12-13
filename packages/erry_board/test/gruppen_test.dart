import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'engine_test.dart' show el;

/// Wendet eine Operation auf die Liste an, wie es die Datenbank täte.
List<BoardElement> anwenden(List<BoardElement> liste, BoardOperation op) {
  final felder = {for (final e in liste) e.id: e.felder};
  for (final a in op.aenderungen) {
    felder[a.id] = {...?felder[a.id], ...a.nachher};
  }
  final neu = [
    for (final MapEntry(:key, :value) in felder.entries)
      if (value['geloeschtAm'] == null) BoardElement.ausFeldern(key, value),
  ]..sort((a, b) => a.reihenfolge.compareTo(b.reihenfolge));
  return neu;
}

void main() {
  late Szene s;
  late List<BoardElement> liste;
  void stand(List<BoardElement> l) {
    liste = l;
    s.aktualisieren(l);
  }

  setUp(() {
    s = Szene();
    stand([
      el('a', 0, 0, reihe: 'a'),
      el('b', 200, 100, reihe: 'b'),
      el('c', 500, 0, reihe: 'c'),
    ]);
  });

  String gruppieren(Set<String> ids) {
    final (op, g) = BoardBefehle.gruppieren(s, ids)!;
    stand(anwenden(liste, op));
    return g;
  }

  test('Gruppieren: unsichtbare Gruppe mit gemeinsamem Umriss', () {
    final g = gruppieren({'a', 'b'});
    final gruppe = s.element(g)!;
    expect(gruppe.istGruppe, isTrue);
    expect(gruppe.rechteck, const Rect.fromLTRB(0, 0, 300, 150));
    expect(s.kinderVon(g), unorderedEquals(['a', 'b']));
    // Klick trifft das Teil, ausgewählt wird die Gruppe.
    final treffer = s.amPunkt(const Offset(10, 10))!;
    expect(treffer.id, 'a');
    expect(s.waehlbar(treffer.id), g);
    expect(s.waehlbar(treffer.id, innen: g), 'a');
    // Lasso nimmt die Gruppe als Ganzes.
    expect(
      s.innerhalb(const Rect.fromLTRB(-10, -10, 400, 400)).map((e) => e.id),
      [g],
    );
  });

  test('Gruppe verschieben nimmt den Inhalt mit, ⌘Z holt alles zurück', () {
    final g = gruppieren({'a', 'b'});
    final op = BoardBefehle.verschieben(s, {g}, const Offset(10, 20));
    stand(anwenden(liste, op));
    expect(s.element('a')!.rechteck.topLeft, const Offset(10, 20));
    expect(s.element('b')!.rechteck.topLeft, const Offset(210, 120));
    expect(s.element('c')!.x, 500);
    stand(anwenden(liste, op.umgekehrt));
    expect(s.element('a')!.x, 0);
  });

  test('Ziehen und Drehen der ausgewählten Gruppe', () {
    final g = gruppieren({'a', 'b'});
    final a = Auswahl();
    final b = AuswahlBedienung(s, a, Kamera())
      ..druck(const Offset(10, 10), umschalt: false);
    expect(a.ids, {g});
    b.bewegung(const Offset(40, 10), umschalt: false, einrasten: false);
    expect(s.element('a')!.x, 30);
    expect(s.element('b')!.x, 230);
    expect(s.element(g)!.x, 30);
    stand(anwenden(liste, b.los(bewegt: true)!));
    expect(s.element('b')!.x, 230);

    // Drehgriff über der Mitte (180, 75), um 90° nach rechts ziehen.
    final mitte = s.element(g)!.mitte;
    final griff = griffeAufBild([
      s.element(g)!,
    ], Kamera()).firstWhere((x) => x.$1 == Griff.drehen).$2;
    b
      ..druck(griff, umschalt: false)
      ..bewegung(mitte + Offset(mitte.dy - griff.dy, 0), umschalt: false);
    final gedreht = s.element('a')!;
    expect(gedreht.drehung, closeTo(math.pi / 2, 1e-6));
    // Die Mitte von a ist um die Gruppenmitte gewandert.
    const vorher = Offset(80, 25);
    final d = vorher - mitte;
    expect(
      (gedreht.mitte - (mitte + Offset(-d.dy, d.dx))).distance,
      lessThan(1e-6),
    );
    b.abbrechen();
  });

  test('Verschachtelt, auflösen und duplizieren', () {
    final innen = gruppieren({'a', 'b'});
    final aussen = gruppieren({innen, 'c'});
    expect(s.element(innen)!.eltern, aussen);
    expect(s.waehlbar('a'), aussen);
    expect(s.waehlbar('a', innen: aussen), innen);
    expect(s.mitKindern({aussen}), {aussen, innen, 'a', 'b', 'c'});

    final (kopie, neu) = BoardBefehle.duplizieren(s, {aussen}, seiteId: 's');
    expect(neu, hasLength(1));
    stand(anwenden(liste, kopie));
    expect(s.mitKindern(neu), hasLength(5));
    expect(s.element(neu.single)!.x, 16);

    final (los, teile) = BoardBefehle.aufloesen(s, {aussen})!;
    stand(anwenden(liste, los));
    expect(s.element(aussen), isNull);
    expect(teile, {innen, 'c'});
    expect(s.element(innen)!.eltern, isNull);
    expect(s.element('a')!.eltern, innen);
  });

  test('Ausrichten bewegt Gruppen als Ganzes', () {
    final g = gruppieren({'a', 'b'});
    final op = BoardBefehle.anordnen(s, {g, 'c'}, Anordnen.unten)!;
    stand(anwenden(liste, op));
    // Gruppe unten bei 150, c (Höhe 50) rutscht auf 100.
    expect(s.element('c')!.y, 100);
    expect(s.element('a')!.y, 0);
  });
}
