import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/navigation.dart';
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

  testWidgets('Zurück und Vor', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
    ))!;
    expect(nav.kannZurueck, isFalse);
    nav.uebersicht(p.id);
    nav.seiteOeffnen(p.id, s.id);
    // Gleiches Ziel zweimal zählt nur einmal.
    nav.seiteOeffnen(p.id, s.id);
    await warten(t);

    await t.tap(find.byKey(const ValueKey('zurueck')));
    await warten(t);
    expect((nav.ziel as ZielProjekt).seiteId, isNull);
    nav.zurueck();
    expect(nav.ziel, isA<ZielHeute>());
    expect(nav.kannZurueck, isFalse);
    nav.vor();
    nav.vor();
    expect((nav.ziel as ZielProjekt).seiteId, s.id);
    expect(nav.kannVor, isFalse);

    // Neuer Weg löscht das Vor.
    nav.zurueck();
    nav.heute();
    expect(nav.kannVor, isFalse);
    await warten(t);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });

  testWidgets('Projekt in der Seitenleiste aufklappen', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Recherche'),
    ))!;
    await warten(t);
    expect(find.text('Recherche'), findsNothing);

    await t.tap(find.byKey(const ValueKey('klappen:Entwerfen')));
    await warten(t);
    expect(nav.aufgeklappt(p.id), isTrue);
    await t.tap(find.text('Recherche'));
    await warten(t);
    expect((nav.ziel as ZielProjekt).seiteId, s.id);

    await t.tap(find.byKey(const ValueKey('klappen:Entwerfen')));
    await warten(t);
    expect(find.text('Recherche'), findsNothing);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
