import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ziehen sortiert live um und meldet die neuen Nachbarn', (
    tester,
  ) async {
    (String, String?, String?)? gemeldet;
    await tester.pumpWidget(
      ErryTheme(
        colors: ErryColors.light,
        brightness: Brightness.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 200,
                    child: ErrySortierbar<String>(
                      eintraege: const ['A', 'B', 'C'],
                      schluessel: (e) => e,
                      anordnen: (context, k) => Column(children: k),
                      bauen: (context, e) =>
                          SizedBox(height: 40, child: Text('Eintrag $e')),
                      onVerschoben: (e, davor, danach) =>
                          gemeldet = (e, davor, danach),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final g = await tester.startGesture(
      tester.getCenter(find.text('Eintrag A')),
    );
    for (var i = 0; i < 5; i++) {
      await g.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // B ist schon während des Ziehens nach oben gerückt.
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Eintrag B').first).dy, lessThan(40));
    await g.up();
    await tester.pumpAndSettle();
    expect(gemeldet, ('A', 'B', 'C'));
  });
}
