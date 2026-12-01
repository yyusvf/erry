import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/datum.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Heute: Überfälliges, Termine und Aufgaben, Zuordnung', (
    t,
  ) async {
    final (daten, nav) = await starten(t);
    // Jeder Datenbank-Schritt einzeln: Die offenen Abfragen der Seite
    // laufen in der Test-Zeit und brauchen dazwischen einen Takt.
    Future<T> db<T>(Future<T> Function() f) async {
      final r = await t.runAsync(f);
      await t.pump();
      return r as T;
    }

    final heute = tag(DateTime.now());
    final b = await db(() => daten.neuerBereich('Uni'));
    final e3 = await db(() => daten.neuesProjekt(b.id, 'Entwerfen 3'));
    await db(() => daten.neueRegel(e3.id, stichworte: ['korrektur']));
    final a = await db(() => daten.neueAufgabe(e3.id, 'Grundriss'));
    await db(
      () => daten.speichernAufgabe(
        a.kopie(faelligAm: heute.subtract(const Duration(days: 2))),
      ),
    );
    final g = await db(() => daten.neueAufgabe(e3.id, 'Collage'));
    await db(() => daten.speichernAufgabe(g.kopie(geplantFuer: heute)));
    await db(
      () => daten.termineSpiegeln(
        [
          Termin(
            id: 'k1',
            titel: 'Korrektur',
            start: heute.add(const Duration(hours: 23)),
            ende: heute.add(const Duration(hours: 23, minutes: 30)),
          ),
          Termin(
            id: 'k2',
            titel: 'Zahnarzt',
            start: heute.add(const Duration(days: 2, hours: 9)),
            ende: heute.add(const Duration(days: 2, hours: 10)),
          ),
        ],
        von: heute,
        bis: heute.add(const Duration(days: 56)),
      ),
    );
    nav.heute();
    await warten(t);
    await warten(t);
    expect(find.text('Überfällig'), findsOneWidget);
    expect(find.text('Grundriss'), findsOneWidget);
    expect(find.text('Collage'), findsOneWidget);
    expect(find.byKey(const ValueKey('termin:Korrektur')), findsOneWidget);
    expect(find.byKey(const ValueKey('termin:Zahnarzt')), findsOneWidget);
    // Korrektur gehört per Regel zu „Entwerfen 3“ (Projekt-Marke).
    expect(find.text('Entwerfen 3'), findsWidgets);

    // Abhaken in Heute.
    await t.tap(find.byKey(const ValueKey('heuteHaken:Collage')));
    await warten(t);
    await warten(t);
    final alle = await db(() => daten.alleAufgaben().first);
    expect(alle.firstWhere((a) => a.titel == 'Collage').erledigt, isTrue);
    expect(find.text('Collage'), findsOneWidget); // bleibt durchgestrichen
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
