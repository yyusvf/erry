import 'dart:ui' as ui;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> flaeche(int b, int h) {
  final r = ui.PictureRecorder();
  Canvas(r).drawRect(
    Rect.fromLTWH(0, 0, b.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFF808080),
  );
  return r.endRecording().toImage(b, h);
}

void main() {
  // A4 hoch, 595 × 842 auf dem Board.
  const seite = BoardElement(
    id: 'p',
    seiteId: 's',
    art: ElementArt.pdf,
    x: 0,
    y: 0,
    breite: 595,
    hoehe: 842,
    reihenfolge: 'a',
    datei: 'plan.pdf',
    stil: {'seite': 2},
  );

  testWidgets('Ganze Seite bei kleinem Zoom, Kacheln nur fürs Sichtbare', (
    t,
  ) async {
    final auftraege = <String>[];
    final s = PdfSpeicher(
      rendern:
          (
            datei,
            nr, {
            required x,
            required y,
            required breite,
            required hoehe,
            required ganzBreite,
            required ganzHoehe,
          }) async {
            auftraege.add('$nr $x,$y ${breite}x$hoehe von $ganzBreite');
            return flaeche(breite, hoehe);
          },
    );
    Future<void> zeichnen(double zoom, Rect sichtbar) async {
      final r = ui.PictureRecorder();
      s
        ..neuesBild()
        ..zeichnen(
          Canvas(r),
          seite,
          zoom: zoom,
          pixelDichte: 2,
          sichtbar: sichtbar,
        );
      r.endRecording().dispose();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }

    // 50 %: 595 Pixel breit → Stufe 1024, ganze Seite.
    await zeichnen(0.5, const Rect.fromLTWH(-100, -100, 2000, 2000));
    expect(auftraege, ['2 0,0 1024x1449 von 1024']);

    // 800 %: 9520 Pixel breit → Kacheln in Stufe 16384, nur oben links
    // sichtbar (100 × 60 Board-Punkte).
    auftraege.clear();
    await zeichnen(8, const Rect.fromLTWH(0, 0, 100, 60));
    final kacheln = auftraege.where((a) => a.endsWith('von 16384')).toList();
    expect(kacheln, isNotEmpty);
    // 100 von 595 Punkten = 2753 Pixel → 3 Kacheln breit, 2 hoch.
    expect(kacheln, hasLength(6));
    expect(kacheln.first, '2 0,0 1024x1024 von 16384');
    // Darunter die ganze Seite in Stufe 2048 als Grundlage.
    expect(auftraege, contains('2 0,0 2048x2898 von 2048'));
    s.dispose();
  });
}
