import 'package:erry_board/erry_board.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Trackpad: Zusammenziehen zoomt', (tester) async {
    final kamera = Kamera();
    await tester.pumpWidget(
      ErryTheme(
        colors: ErryColors.dark,
        brightness: Brightness.dark,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: BoardAnsicht(szene: Szene(), kamera: kamera),
        ),
      ),
    );
    final g = await tester.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(const Offset(400, 300));
    await g.panZoomUpdate(const Offset(400, 300), scale: 1.5);
    await g.panZoomUpdate(const Offset(400, 300), scale: 2);
    await g.panZoomEnd();
    await tester.pump();
    expect(kamera.zoom, closeTo(2, 1e-6));
  });

  testWidgets('Trackpad: Wischen läuft mit Schwung nach, Auflegen stoppt', (
    tester,
  ) async {
    final kamera = Kamera();
    await tester.pumpWidget(
      ErryTheme(
        colors: ErryColors.dark,
        brightness: Brightness.dark,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: BoardAnsicht(szene: Szene(), kamera: kamera),
        ),
      ),
    );
    const p = Offset(400, 300);
    final g = await tester.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(p);
    for (var i = 1; i <= 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await g.panZoomUpdate(
        p,
        pan: Offset(-20.0 * i, 0),
        timeStamp: Duration(milliseconds: 16 * i),
      );
    }
    await g.panZoomEnd();
    final beimLoslassen = kamera.pan.dx;
    expect(beimLoslassen, closeTo(-120, 1e-6));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 200));
    final spaeter = kamera.pan.dx;
    expect(spaeter, lessThan(beimLoslassen - 50), reason: 'Nachlauf');
    // Finger wieder auflegen: sofort stehen.
    final g2 = await tester.createGesture(kind: PointerDeviceKind.trackpad);
    await g2.panZoomStart(p);
    final halt = kamera.pan.dx;
    await tester.pump(const Duration(milliseconds: 300));
    expect(kamera.pan.dx, halt);
    await g2.panZoomEnd();
    await tester.pumpAndSettle();
  });
}
