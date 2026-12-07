import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/navigation.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Rechte Leiste: Reiter öffnen, wechseln und schließen', (
    t,
  ) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
    ))!;
    await t.runAsync(() => daten.neueAufgabe(p.id, 'Grundriss'));
    nav.seiteOeffnen(p.id, s.id);
    await warten(t);
    // Auf Text-Seiten bleibt der Reiter Einstellungen zu.
    expect(nav.rechts, RechterReiter.einstellungen);
    expect(find.byKey(const ValueKey('rechts:einstellungen')), findsNothing);

    final aufgaben = find.byKey(const ValueKey('knopf:Aufgaben'));
    await t.tap(aufgaben);
    await warten(t);
    expect(find.byKey(const ValueKey('rechts:aufgaben')), findsOneWidget);
    expect(find.text('Grundriss'), findsOneWidget);
    // Kein Reiter Einstellungen auf Text-Seiten.
    expect(find.byKey(const ValueKey('reiter:einstellungen')), findsNothing);

    // In der Leiste selbst wechseln.
    await t.tap(find.byKey(const ValueKey('reiter:termine')));
    await warten(t);
    expect(nav.rechts, RechterReiter.termine);
    expect(find.byKey(const ValueKey('rechts:termine')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('knopf:Termine')));
    await warten(t);
    expect(nav.rechts, isNull);
    expect(find.byKey(const ValueKey('rechts:termine')), findsNothing);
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
