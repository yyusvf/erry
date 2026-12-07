import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

BoardElement el(
  String id,
  double x,
  double y, {
  double b = 100,
  double h = 50,
  double drehung = 0,
  String reihe = 'a',
  ElementArt art = ElementArt.notiz,
}) => BoardElement(
  id: id,
  seiteId: 's',
  art: art,
  x: x,
  y: y,
  breite: b,
  hoehe: h,
  drehung: drehung,
  reihenfolge: reihe,
  inhalt: 'Notiz $id',
);

void main() {
  test('Kamera: Umrechnen und Zoom um einen festen Punkt', () {
    final k = Kamera(pan: const Offset(100, 50), zoom: 2);
    expect(k.bildZuWelt(const Offset(300, 250)), const Offset(100, 100));
    expect(k.weltZuBild(const Offset(100, 100)), const Offset(300, 250));
    const p = Offset(400, 300);
    final vorher = k.bildZuWelt(p);
    k.zoomUm(p, 1.7);
    expect((k.bildZuWelt(p) - vorher).distance, lessThan(1e-9));
    k.zoomAuf(p, 1000);
    expect(k.zoom, ErryBoard.zoomMax);
    expect(Kamera.naechsteStufe(1, groesser: true), 1.5);
    expect(Kamera.naechsteStufe(1, groesser: false), 0.75);
    final (pan, z) = Kamera.eingepasst(
      const Rect.fromLTWH(0, 0, 2000, 1000),
      const Size(1048, 1096),
    );
    expect(z, closeTo(0.476, 0.001));
    expect(pan.dx + 1000 * z, closeTo(524, 0.01)); // mittig
  });

  test('Index findet nur Berührtes, Szene trifft gedrehte Elemente', () {
    final s = Szene()
      ..aktualisieren([
        el('a', 0, 0, reihe: 'a'),
        el('b', 50, 0, reihe: 'b'), // überdeckt a teilweise
        el('c', 5000, 5000, reihe: 'c'),
        el('d', 300, 300, b: 200, h: 20, drehung: math.pi / 2, reihe: 'd'),
      ]);
    expect(s.sichtbar(const Rect.fromLTWH(0, 0, 400, 400)).map((e) => e.id), [
      'a',
      'b',
      'd',
    ]);
    expect(s.amPunkt(const Offset(75, 25))!.id, 'b'); // oberstes
    expect(s.amPunkt(const Offset(10, 25))!.id, 'a');
    // d steht senkrecht: um die Mitte (400, 310) gedreht.
    expect(s.amPunkt(const Offset(400, 230))!.id, 'd');
    expect(s.amPunkt(const Offset(480, 310)), isNull);
    // Aktualisieren entfernt Verschwundenes.
    s.aktualisieren([el('a', 0, 0)]);
    expect(s.amPunkt(const Offset(75, 25))!.id, 'a');
    expect(s.sichtbar(const Rect.fromLTWH(4900, 4900, 200, 200)), isEmpty);
  });

  test('Zeichnen: 1000 Elemente, nur Sichtbares, schnell', () {
    final rnd = math.Random(1);
    final liste = [
      for (var i = 0; i < 1000; i++)
        el(
          'e$i',
          rnd.nextDouble() * 20000,
          rnd.nextDouble() * 20000,
          b: 220,
          h: 150,
          reihe: i.toString().padLeft(4, '0'),
          art: ElementArt.values[i % 3],
        ),
    ];
    final s = Szene()..aktualisieren(liste);
    final k = Kamera(zoom: 0.25);
    final maler = BoardMaler(
      szene: s,
      kamera: k,
      farben: ErryColors.light,
      texte: TextSpeicher(),
    );
    const groesse = Size(1800, 1100);
    // Aufwärmen (Textlayout landet im Speicher), dann messen.
    void bild() {
      final r = ui.PictureRecorder();
      maler.paint(Canvas(r), groesse);
      r.endRecording().dispose();
    }

    bild();
    final uhr = Stopwatch()..start();
    for (var i = 0; i < 60; i++) {
      k.schieben(const Offset(-20, -12));
      bild();
    }
    uhr.stop();
    final proBild = uhr.elapsedMicroseconds / 60 / 1000;
    // ignore: avoid_print
    print(
      'Zeichnen: ${proBild.toStringAsFixed(2)} ms pro Bild, '
      '${BoardMaler.zuletztGezeichnet} sichtbar',
    );
    expect(BoardMaler.zuletztGezeichnet, lessThan(1000));
    expect(proBild, lessThan(8));
  });

  test('Szene meldet Vorschau beim Ziehen (Maler zeichnen live)', () {
    final s = Szene()..aktualisieren([el('a', 0, 0)]);
    var gemeldet = 0;
    s.addListener(() => gemeldet++);
    s.vorschau([el('a', 40, 0)]);
    expect(gemeldet, 1);
    expect(s.element('a')!.x, 40);
    s.vorschauEnde();
    expect(gemeldet, 2);
  });
}
