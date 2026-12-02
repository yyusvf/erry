import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry/datum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<(ErryDaten, Navigation)> starten(WidgetTester tester) async {
  tester.view.physicalSize = const Size(2800, 1800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  final daten = await tester.runAsync(
    () => ErryDaten.oeffnen(ErryDatenbank(NativeDatabase.memory())),
  );
  final dienste = Dienste.ohneGoogle(daten!);
  final nav = Navigation(dienste);
  await tester.pumpWidget(
    ErryApp(dienste: dienste, navigation: nav, modus: Brightness.light),
  );
  await tester.pumpAndSettle();
  return (daten, nav);
}

/// Sauber beenden.
Future<void> beenden(WidgetTester t, ErryDaten daten) async {
  // Oberfläche abbauen; die Datenbank-Abfragen räumen danach mit kurzen
  // Timern auf, die hier abgearbeitet werden.
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
  debugDefaultTargetPlatformOverride = null;
}

Future<void> warten(WidgetTester tester) async {
  // Datenbank-Streams laufen außerhalb der Test-Zeit.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Projekt anlegen: Dialog, Seitenleiste, Übersicht', (t) async {
    final (daten, nav) = await starten(t);
    expect(find.text('Neues Projekt'), findsOneWidget);
    await t.tap(find.text('Neues Projekt'));
    await warten(t);
    await t.enterText(find.byType(EditableText).at(0), 'Entwerfen 3');
    await t.tap(find.text('+ Neuer Bereich'));
    await warten(t);
    await t.enterText(find.byType(EditableText).at(1), 'Uni');
    await t.tap(find.text('Anlegen'));
    await warten(t);

    expect(find.text('Uni'), findsOneWidget); // Bereich in der Seitenleiste
    expect(find.text('Entwerfen 3'), findsWidgets);
    expect(nav.ziel, isA<ZielProjekt>());
    expect(find.text('Board'), findsOneWidget); // erste Seite
    expect(find.text('Neuer Text'), findsOneWidget);

    // Seite öffnen und per Projektname zurück zur Übersicht.
    await t.tap(find.text('Board'));
    await warten(t);
    expect(find.byType(BoardAnsicht), findsOneWidget);
    nav.nachOben();
    await warten(t);
    expect(find.text('Neuer Text'), findsOneWidget);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });

  testWidgets('Seitenleiste ein- und ausklappen, Heute, Papierkorb', (t) async {
    final (daten, nav) = await starten(t);
    expect(find.text('Nichts geplant'), findsOneWidget);
    nav.seitenleisteUmschalten();
    await warten(t);
    expect(nav.seitenleiste, isFalse);
    nav.seitenleisteUmschalten();
    nav.papierkorb();
    await warten(t);
    expect(find.text('Der Papierkorb ist leer.'), findsOneWidget);
    await beenden(t, daten);
  });

  test('datumKurz', () {
    final jetzt = DateTime(2026, 12, 1, 15); // Dienstag
    expect(datumKurz(DateTime(2026, 12, 1), jetzt), 'heute');
    expect(datumKurz(DateTime(2026, 12, 2), jetzt), 'morgen');
    expect(datumKurz(DateTime(2026, 11, 30), jetzt), 'gestern');
    expect(datumKurz(DateTime(2026, 12, 4), jetzt), 'Fr');
    expect(datumKurz(DateTime(2026, 12, 18), jetzt), '18. Dez');
    expect(datumKurz(DateTime(2027, 1, 18), jetzt), '18. Jan 2027');
  });

  testWidgets('Aufgaben: anlegen, Unteraufgabe, abhaken, Fortschritt', (
    t,
  ) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    nav.uebersicht(p.id);
    await warten(t);

    Future<void> eintippen(String text) async {
      await t.enterText(find.byKey(const ValueKey('feld:Aufgabe')), text);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await warten(t);
    }

    await t.tap(find.text('Aufgabe'));
    await warten(t);
    await eintippen('Grundriss');
    await eintippen('Collage');
    expect(find.text('Grundriss'), findsOneWidget);
    expect(find.text('Collage'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);

    // Unteraufgabe direkt in der Datenbank, dann abhaken über die Oberfläche.
    final alle = (await t.runAsync(() => daten.aufgaben(p.id).first))!;
    final g = alle.firstWhere((a) => a.titel == 'Grundriss');
    await t.runAsync(() => daten.neueAufgabe(p.id, 'Maße', elternId: g.id));
    await warten(t);
    expect(find.text('Maße'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget); // Fortschritt der Aufgabe

    await t.tap(find.byKey(const ValueKey('haken:Collage')));
    await warten(t);
    expect(find.text('1/2'), findsOneWidget);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
