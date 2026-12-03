import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Board in der App: Trackpad zoomt', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    final ansicht = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    final kamera = ansicht.widget.kamera;
    final vorher = kamera.zoom;
    final mitte = t.getCenter(find.byType(BoardAnsicht));
    final g = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await g.panZoomStart(mitte);
    await g.panZoomUpdate(mitte, scale: 1.5);
    await g.panZoomUpdate(mitte, scale: 2);
    await g.panZoomEnd();
    await t.pump();
    expect(kamera.zoom, closeTo(vorher * 2, 1e-6));
    await beenden(t, daten);
  });
}
