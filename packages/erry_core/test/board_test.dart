import 'package:erry_core/erry_core.dart';
import 'package:test/test.dart';

void main() {
  const e = BoardElement(
    id: 'e1',
    seiteId: 's1',
    art: ElementArt.notiz,
    x: 10,
    y: 20,
    breite: 200,
    hoehe: 120,
    reihenfolge: 'a',
    inhalt: 'Lichtkonzept',
    stil: {'fuellung': '#F2E3B3', 'schriftGroesse': 15},
  );

  test('Felder hin und zurück, Stil-Werte einzeln', () {
    final f = e.felder;
    expect(f['s.fuellung'], '#F2E3B3');
    expect(f.containsKey('stil'), isFalse);
    final wieder = BoardElement.ausFeldern('e1', f);
    expect(wieder.felder, f);
    expect(BoardElement.vollstaendig({'seiteId': 's1'}), isFalse);
    expect(BoardElement.vollstaendig(f), isTrue);
  });

  test('Operation nur mit geänderten Feldern, Gegen-Operation stimmt', () {
    final op = BoardOperation.aendern('Verschieben', [
      e,
    ], (x) => {'x': x.x + 5, 'y': x.y});
    final a = op.aenderungen.single;
    expect(a.vorher, {'x': 10.0, 'y': 20.0});
    expect(a.nachher, {'x': 15.0, 'y': 20.0});
    expect(op.umgekehrt.aenderungen.single.nachher, {'x': 10.0, 'y': 20.0});
    expect(BoardOperation.aendern('Nichts', [e], (_) => {}).leer, isTrue);
  });

  test('Verlauf: rückgängig, wiederholen, neue Operation leert Vorwärts', () {
    final v = Verlauf();
    final a = BoardOperation.aendern('A', [e], (_) => {'x': 1.0});
    final b = BoardOperation.aendern('B', [e], (_) => {'x': 2.0});
    v
      ..merken(a)
      ..merken(b);
    expect(v.naechstesZurueck, 'B');
    expect(v.zurueck()!.aenderungen.single.nachher, {'x': 10.0});
    expect(v.kannVor, isTrue);
    expect(v.vor()!.name, 'B');
    v.zurueck();
    v.merken(BoardOperation.aendern('C', [e], (_) => {'x': 3.0}));
    expect(v.kannVor, isFalse);
  });
}
