import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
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

  void tun(BoardOperation op) => stand(anwenden(liste, op));

  const titel = BenannterStil(
    id: 'st',
    name: 'Titel',
    stil: {'groesse': 32, 'farbe': '#111111'},
  );

  setUp(() {
    s = Szene()..stile = {'st': titel};
    stand([
      BoardElement.ausFeldern('a', {
        ...el('a', 0, 0).felder,
        's.groesse': 12,
        's.farbe': '#222222',
      }),
      el('b', 200, 0),
    ]);
  });

  test('Zuweisen: Werte kommen aus dem Stil, eigene fallen weg', () {
    tun(BoardBefehle.stilZuweisen(s, {'a', 'b'}, titel));
    for (final id in ['a', 'b']) {
      expect(s.gespeichert(id)!.stilId, 'st');
      expect(s.gespeichert(id)!.stil.containsKey('groesse'), isFalse);
      expect(s.element(id)!.stil['groesse'], 32);
    }
    // Stil ändern: alle folgen.
    s.stile = {
      'st': const BenannterStil(id: 'st', name: 'Titel', stil: {'groesse': 40}),
    };
    expect(s.element('b')!.stil['groesse'], 40);
  });

  test('Abweichung, zurücksetzen, Stil entfernen', () {
    tun(BoardBefehle.stilZuweisen(s, {'a'}, titel));
    tun(
      BoardOperation.aendern('x', [
        s.gespeichert('a')!,
      ], (_) => {'s.groesse': 20}),
    );
    expect(s.element('a')!.stil['groesse'], 20);
    expect(s.abweichungen('a').keys, ['groesse']);
    tun(BoardBefehle.aufStilZuruecksetzen(s, {'a'}));
    expect(s.abweichungen('a'), isEmpty);
    expect(s.element('a')!.stil['groesse'], 32);
    // Ohne Stil bleibt das Aussehen als eigene Werte.
    tun(BoardBefehle.stilZuweisen(s, {'a'}, null));
    expect(s.gespeichert('a')!.stilId, isNull);
    expect(s.gespeichert('a')!.stil['groesse'], 32);
  });
}
