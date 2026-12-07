import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/navigation.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('⌘K: suchen, mit Pfeil und Enter öffnen; Seite in den '
      'Papierkorb und zurück', (t) async {
    final (daten, nav) = await starten(t);
    Future<T> db<T>(Future<T> Function() f) async {
      final r = await t.runAsync(f);
      await t.pump();
      return r as T;
    }

    final b = await db(() => daten.neuerBereich('Uni'));
    final p = await db(() => daten.neuesProjekt(b.id, 'Entwerfen'));
    final s = await db(() => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'));
    await db(
      () => daten.textSpeichern(
        s.id,
        const TextDokument([
          TextBlock(id: 'a', art: BlockArt.absatz, text: 'Terrazzo, hell'),
        ]),
        basis: null,
      ),
    );
    await db(() => daten.neueAufgabe(p.id, 'Terrazzo-Muster bestellen'));

    // Wie ⌘K bzw. Strg+K (das Kürzel hängt vom echten System ab, die
    // Tests laufen auch auf Linux).
    nav.suche();
    await warten(t);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('feld:Suche')), findsOneWidget);
    // Ohne Eingabe: Projekte zum Springen.
    expect(find.byKey(const ValueKey('treffer:Entwerfen')), findsOneWidget);

    await t.enterText(find.byKey(const ValueKey('feld:Suche')), 'terra');
    await t.pump(const Duration(milliseconds: 100));
    await warten(t);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('treffer:Notizen')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('treffer:Terrazzo-Muster bestellen')),
      findsOneWidget,
    );

    // Den Seiten-Treffer per Tastatur wählen und öffnen.
    final reihenfolge = (await db(() => daten.suchen('terra')))
        .map((x) => x.titel)
        .toList();
    final schritte = reihenfolge.indexOf('Notizen');
    for (var i = 0; i < schritte; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await t.testTextInput.receiveAction(TextInputAction.done);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('feld:Suche')), findsNothing);
    final ziel = nav.ziel;
    expect(ziel, isA<ZielProjekt>());
    expect((ziel as ZielProjekt).seiteId, s.id);

    // Seite in den Papierkorb: sie verschwindet aus der Suche und kommt
    // im Papierkorb wieder zurück.
    await db(() => daten.seiteInPapierkorb(s.id));
    await warten(t);
    await warten(t);
    expect(nav.ziel, isA<ZielProjekt>());
    expect((nav.ziel as ZielProjekt).seiteId, isNull); // zurück zur Übersicht
    expect(
      (await db(() => daten.suchen('terra'))).map((x) => x.titel),
      isNot(contains('Notizen')),
    );
    nav.papierkorb();
    await warten(t);
    await warten(t);
    expect(find.text('Notizen'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('knopf:Wiederherstellen Notizen')));
    await warten(t);
    await warten(t);
    expect(
      (await db(() => daten.suchen('terra'))).map((x) => x.titel),
      contains('Notizen'),
    );
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });

  testWidgets('⌘K findet Einträge im Eingang (PHASE-3.md, Schritt 6)', (
    t,
  ) async {
    final (daten, nav) = await starten(t);
    await t.runAsync(
      () => daten.eingangHinzufuegen(
        art: EingangArt.link,
        inhalt: 'https://www.archdaily.com/1/haus',
        angaben: {'titel': 'Haus am See'},
      ),
    );
    await warten(t);
    nav.suche();
    await warten(t);
    await warten(t);
    await t.enterText(find.byKey(const ValueKey('feld:Suche')), 'haus see');
    await t.pump(const Duration(milliseconds: 100));
    await warten(t);
    await warten(t);
    await warten(t);
    expect(find.byKey(const ValueKey('treffer:Haus am See')), findsOneWidget);
    expect(find.text('Eingang'), findsWidgets);
    await t.tap(find.byKey(const ValueKey('treffer:Haus am See')));
    await warten(t);
    await warten(t);
    expect(nav.ziel, isA<ZielEingang>());
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
