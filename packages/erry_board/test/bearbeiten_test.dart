import 'dart:math' as math;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

BoardElement el({double drehung = 0, double x = 0, double y = 0}) =>
    BoardElement(
      id: 'e',
      seiteId: 's',
      art: ElementArt.form,
      x: x,
      y: y,
      breite: 100,
      hoehe: 50,
      drehung: drehung,
      reihenfolge: 'a',
      inhalt: 'rechteck',
    );

BoardElement mit(BoardElement e, Map<String, Object?> f) =>
    BoardElement.ausFeldern(e.id, {...e.felder, ...f});

void main() {
  test('Ecke ziehen: die gegenüberliegende Ecke bleibt stehen', () {
    final e = el();
    final n = mit(
      e,
      groesseAendern(e, Griff.untenRechts, const Offset(150, 80)),
    );
    expect(n.rechteck, const Rect.fromLTWH(0, 0, 150, 80));
    final m = mit(
      e,
      groesseAendern(e, Griff.obenLinks, const Offset(-20, -10)),
    );
    expect(m.rechteck, const Rect.fromLTRB(-20, -10, 100, 50));
  });

  test('Proportional: Seitenverhältnis bleibt', () {
    final e = el();
    final n = mit(
      e,
      groesseAendern(
        e,
        Griff.untenRechts,
        const Offset(300, 60),
        proportional: true,
      ),
    );
    expect(n.breite / n.hoehe, closeTo(2, 1e-9));
    expect(n.breite, 300);
  });

  test('Gedrehtes Element: feste Seite bleibt an ihrem Platz', () {
    final e = el(drehung: math.pi / 4);
    final fest = griffPunkt(e, Griff.links);
    // Rechten Griff 30 Einheiten entlang der gedrehten Achse ziehen.
    final ziel =
        griffPunkt(e, Griff.rechts) +
        Offset(math.cos(math.pi / 4), math.sin(math.pi / 4)) * 30;
    final n = mit(e, groesseAendern(e, Griff.rechts, ziel));
    expect(n.breite, closeTo(130, 1e-9));
    expect((griffPunkt(n, Griff.links) - fest).distance, lessThan(1e-9));
  });

  test('Drehen und Einrasten in 15°-Schritten', () {
    final e = el(); // Mitte (50, 25)
    final w = neueDrehung(e, const Offset(150, 25), const Offset(50, 125));
    expect(w, closeTo(math.pi / 2, 1e-9));
    final r = neueDrehung(
      e,
      const Offset(150, 25),
      Offset(50 + math.cos(0.3) * 100, 25 + math.sin(0.3) * 100),
      einrasten: true,
    );
    expect(r, closeTo(math.pi / 12, 1e-9)); // 0,3 rad ≈ 17° → 15°
  });

  test('Linie: Endpunkt ziehen', () {
    final l = BoardElement.ausFeldern('l', {
      ...el().felder,
      'inhalt': 'linie',
      'hoehe': 0.0,
    });
    final n = mit(
      l,
      groesseAendern(l, Griff.linienEnde, const Offset(40, -30)),
    );
    expect(n.rechteck.topLeft, Offset.zero);
    expect(n.rechteck.bottomRight, const Offset(40, -30));
  });

  test('Gruppe über die Ecke: proportional um die feste Ecke', () {
    final a = el();
    final b = BoardElement.ausFeldern('b', {...el(x: 100, y: 50).felder});
    final neu = gruppeSkalieren(
      [a, b],
      Griff.untenRechts,
      const Offset(400, 200),
    );
    expect(neu['a'] ?? neu['e'], {
      'x': 0.0,
      'y': 0.0,
      'breite': 200.0,
      'hoehe': 100.0,
    });
    expect(neu['b']!['x'], 200.0);
  });
}
