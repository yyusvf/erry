import 'package:erry/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Musterseite startet, Dialog öffnet und schließt', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(3200, 2800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ErryApp());
    expect(find.text('Erry · Musterseite'), findsOneWidget);
    expect(find.text('Neues Projekt'), findsNothing);

    await tester.tap(find.text('Dialog zeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Neues Projekt'), findsOneWidget);

    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(find.text('Neues Projekt'), findsNothing);
  });

  testWidgets('Dunkelmodus lässt sich wählen', (tester) async {
    tester.view.physicalSize = const Size(3200, 2800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ErryApp());
    await tester.tap(find.text('Dunkel (Entwurf)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
