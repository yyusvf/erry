import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_core/erry_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Aufgaben-Panel öffnen und schließen', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
    ))!;
    await t.runAsync(() => daten.neueAufgabe(p.id, 'Grundriss'));
    nav.seiteOeffnen(p.id, s.id);
    await warten(t);
    final knopf = find.byKey(const ValueKey('knopf:Aufgaben'));
    await t.tap(knopf);
    await warten(t);
    expect(find.byKey(const ValueKey('aufgaben-panel')), findsOneWidget);
    await t.tap(knopf, warnIfMissed: false);
    await warten(t);
    expect(find.byKey(const ValueKey('aufgaben-panel')), findsNothing);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
