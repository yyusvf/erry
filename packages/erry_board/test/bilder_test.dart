import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:erry_board/erry_board.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint8List> pngBild(int b, int h) async {
  final r = ui.PictureRecorder();
  Canvas(r).drawRect(
    Rect.fromLTWH(0, 0, b.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFF336699),
  );
  final bild = await r.endRecording().toImage(b, h);
  final d = await bild.toByteData(format: ui.ImageByteFormat.png);
  return d!.buffer.asUint8List();
}

Future<void> warten(WidgetTester t, BildSpeicher s, bool Function() fertig) =>
    t.runAsync(() async {
      for (var i = 0; i < 200 && !fertig(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });

void main() {
  testWidgets('Stufen: klein dekodiert, größer nachgeladen, Budget hält', (
    t,
  ) async {
    final png = (await t.runAsync(() => pngBild(3000, 1500)))!;
    var geladen = 0;
    final s = BildSpeicher(
      laden: (_) async {
        geladen++;
        return png;
      },
      budget: 3000 * 1500 * 4,
    );
    expect(s.bild('a', 200), isNull, reason: 'lädt erst');
    await warten(t, s, () => s.bild('a', 200) != null);
    final klein = s.bild('a', 200)!;
    expect(klein.width, 256);
    expect(klein.height, 128);
    // Hineinzoomen: bis die große Stufe da ist, die kleine zeigen.
    expect(s.bild('a', 1800), same(klein));
    await warten(t, s, () => s.bild('a', 1800)!.width == 2048);
    expect(s.bild('a', 1800)!.width, 2048);
    expect(geladen, 2);
    // Ein zweites großes Bild verdrängt, was nicht mehr gebraucht wird.
    s.neuesBild();
    s.bild('b', 4000);
    await warten(t, s, () => s.bild('b', 4000)?.width == 3000);
    expect(s.belegt, lessThanOrEqualTo(3000 * 1500 * 4));
    s.dispose();
  });

  testWidgets('Fehlende Datei: keine Endlosschleife, Fläche statt Bild', (
    t,
  ) async {
    var versuche = 0;
    final s = BildSpeicher(
      laden: (_) async {
        versuche++;
        return null;
      },
    );
    s.bild('x', 300);
    await warten(t, s, () => s.kaputt('x'));
    expect(s.kaputt('x'), isTrue);
    s.bild('x', 300);
    s.bild('x', 300);
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    expect(versuche, 1);
    s.dispose();
  });
}
