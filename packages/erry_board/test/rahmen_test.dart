import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'engine_test.dart' show el;
import 'gruppen_test.dart' show anwenden;

void main() {
  late Szene s;
  late List<BoardElement> liste;
  void stand(List<BoardElement> l) {
    liste = l;
    s.aktualisieren(l);
  }

  setUp(() {
    s = Szene();
    stand([el('a', 100, 100, reihe: 'b'), el('b', 2000, 100, reihe: 'c')]);
  });

  String rahmen(Rect r) {
    final (op, id) = BoardBefehle.rahmenAnlegen(s, r, seiteId: 's');
    stand(anwenden(liste, op));
    return id;
  }

  test('Rahmen nimmt auf, was darin liegt, und liegt darunter', () {
    final r = rahmen(const Rect.fromLTWH(0, 0, 595, 842));
    expect(s.element(r)!.papierFormat, 'A4');
    expect(s.element('a')!.eltern, r);
    expect(s.element('b')!.eltern, isNull);
    expect(s.rahmenVon('a'), r);
    // Zeichenreihenfolge: Rahmen, dann sein Inhalt.
    expect(s.elemente.map((e) => e.id).take(2), [r, 'a']);
    // Ein Klick auf den Inhalt trifft den Inhalt, daneben den Rahmen.
    expect(s.amPunkt(const Offset(110, 110))!.id, 'a');
    expect(s.amPunkt(const Offset(400, 600))!.id, r);
  });

  test('Rahmen verschieben nimmt den Inhalt mit, Größe nicht', () {
    final r = rahmen(const Rect.fromLTWH(0, 0, 595, 842));
    final a = Auswahl();
    final b = AuswahlBedienung(s, a, Kamera())
      ..druck(const Offset(400, 600), umschalt: false);
    expect(a.ids, {r});
    b.bewegung(const Offset(450, 600), umschalt: false, einrasten: false);
    stand(anwenden(liste, b.los(bewegt: true)!));
    expect(s.element('a')!.x, 150);
    expect(s.element(r)!.x, 50);

    // Ecke unten rechts ziehen: nur der Rahmen wird größer.
    final ecke = griffeAufBild([
      s.element(r)!,
    ], Kamera()).firstWhere((g) => g.$1 == Griff.untenRechts).$2;
    expect(
      griffeAufBild([s.element(r)!], Kamera()).any((g) => g.$1 == Griff.drehen),
      isFalse,
    );
    b
      ..druck(ecke, umschalt: false)
      ..bewegung(ecke + const Offset(100, 100), umschalt: false);
    stand(anwenden(liste, b.los(bewegt: true)!));
    expect(s.element(r)!.breite, 695);
    expect(s.element(r)!.papierFormat, isNull);
    expect(s.element('a')!.breite, 100);
  });

  test('Hinein- und herausziehen ändert die Zugehörigkeit', () {
    final r = rahmen(const Rect.fromLTWH(0, 0, 595, 842));
    final a = Auswahl();
    final b = AuswahlBedienung(s, a, Kamera())
      ..druck(const Offset(2010, 110), umschalt: false)
      ..bewegung(const Offset(310, 310), umschalt: false, einrasten: false);
    stand(anwenden(liste, b.los(bewegt: true)!));
    expect(s.element('b')!.eltern, r);
    b
      ..druck(const Offset(110, 110), umschalt: false)
      ..bewegung(const Offset(1110, 110), umschalt: false, einrasten: false);
    stand(anwenden(liste, b.los(bewegt: true)!));
    expect(s.element('a')!.eltern, isNull);
    expect(s.rahmenVon('a'), isNull);
  });

  test('Kopien landen im Rahmen, Rahmen-Kopie nimmt ihren Inhalt mit', () {
    final r = rahmen(const Rect.fromLTWH(0, 0, 595, 842));
    final (op, neu) = BoardBefehle.kopien(
      s,
      [s.element('b')!],
      seiteId: 's',
      versatz: const Offset(-1700, 100),
    );
    stand(anwenden(liste, op));
    expect(s.element(neu.single)!.eltern, r);

    final (kopie, ids) = BoardBefehle.duplizieren(s, {r}, seiteId: 's');
    stand(anwenden(liste, kopie));
    expect(ids, hasLength(1));
    expect(s.kinderVon(ids.single), hasLength(2));
  });
}
