import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prototyp/main.dart';

void main() {
  testWidgets('Übersicht, Seiten, Panels und Dialog', (tester) async {
    tester.view.physicalSize = const Size(2640, 1720);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

    await tester.pumpWidget(const PrototypApp());
    await tester.pumpAndSettle();
    expect(find.text('Moodboard'), findsWidgets);

    // Aufgaben-Panel öffnen.
    await tester.tap(find.text('1/4'));
    await tester.pumpAndSettle();
    expect(find.text('Materialcollage'), findsOneWidget);

    // Element auswählen, Einstellungs-Panel zeigt es an.
    await tester.tapAt(const Offset(420, 200));
    await tester.pumpAndSettle();

    // Zur Übersicht über den Projektnamen.
    await tester.tap(find.text('Entwerfen 3').last);
    await tester.pumpAndSettle();
    expect(find.text('Neues Board'), findsOneWidget);

    // Text-Seite öffnen.
    await tester.tap(find.text('Recherche'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Raumprogramm'), findsWidgets);

    // Neues Projekt über den Dialog.
    await tester.tap(find.text('Neues Projekt'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Testprojekt');
    await tester.tap(find.text('Anlegen'));
    await tester.pumpAndSettle();
    expect(find.text('Testprojekt'), findsWidgets);
    expect(find.text('Neues Board'), findsOneWidget);
    expect(tester.takeException(), isNull);
    debugDefaultTargetPlatformOverride = null;
  });
}
