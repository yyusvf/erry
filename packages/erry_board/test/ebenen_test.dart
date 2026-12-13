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

  void tun(BoardOperation op) => stand(anwenden(liste, op));

  setUp(() {
    s = Szene();
    stand([el('grund', 0, 0, b: 500, h: 500, reihe: 'z')]);
  });

  test('Grundebene ist immer da, neue Ebene liegt darüber', () {
    expect(s.ebenen.map((e) => e.id), ['s:ebene']);
    final (op, id) = BoardBefehle.neueEbene(s, seiteId: 's');
    tun(op);
    expect(s.ebenen.map((e) => e.id), ['s:ebene', id]);
    // Ein Element der oberen Ebene liegt über dem Grundriss, obwohl sein
    // Schlüssel kleiner ist.
    stand([
      ...liste,
      BoardElement.ausFeldern('moebel', {
        ...el('moebel', 10, 10, reihe: 'a').felder,
        'ebene': id,
      }),
    ]);
    expect(s.elemente.map((e) => e.id), ['grund', 'moebel']);
    expect(s.amPunkt(const Offset(20, 20))!.id, 'moebel');

    // Grundebene sperren: nicht mehr anklickbar, aber zu sehen.
    tun(
      BoardBefehle.ebeneAendern(s, 's:ebene', 'Sperren', {'s.gesperrt': true}),
    );
    expect(s.amPunkt(const Offset(400, 400)), isNull);
    expect(s.sichtbar(const Rect.fromLTWH(0, 0, 600, 600)), hasLength(2));

    // Möbel-Ebene ausblenden: weg aus Zeichnung und Treffern.
    tun(BoardBefehle.ebeneAendern(s, id, 'Aus', {'s.sichtbar': false}));
    expect(s.sichtbar(const Rect.fromLTWH(0, 0, 600, 600)).map((e) => e.id), [
      'grund',
    ]);
    expect(s.amPunkt(const Offset(20, 20)), isNull);
  });

  test('Sortieren, in Ebene legen, Ebene löschen', () {
    final (op, oben) = BoardBefehle.neueEbene(s, seiteId: 's');
    tun(op);
    tun(BoardBefehle.inEbene(s, {'grund'}, oben));
    expect(s.element('grund')!.ebene, oben);
    tun(BoardBefehle.ebenenSortieren(s, [oben, 's:ebene']));
    expect(s.ebenen.map((e) => e.id), [oben, 's:ebene']);
    tun(BoardBefehle.ebeneLoeschen(s, oben)!);
    expect(s.ebenen.map((e) => e.id), ['s:ebene']);
    expect(s.element('grund')!.ebene, isNull);
    expect(BoardBefehle.ebeneLoeschen(s, 's:ebene'), isNull);
  });
}
