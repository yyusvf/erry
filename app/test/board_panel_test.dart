import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:erry/navigation.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Einstellungs-Panel: Farbe, Größe, Sperren, Standard, '
      'ausblenden', (t) async {
    final semantik = t.ensureSemantics();
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.board, 'Board'),
    ))!;
    await t.runAsync(
      () => daten.boardAnwenden(
        BoardOperation.anlegen([
          BoardElement(
            id: 'n1',
            seiteId: s.id,
            art: ElementArt.notiz,
            x: 0,
            y: 0,
            breite: 200,
            hoehe: 200,
            reihenfolge: 'a',
            inhalt: 'Licht',
          ),
        ], jetzt: DateTime.now()),
      ),
    );
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    expect(
      find.text('Wähle etwas auf dem Board aus, um es einzustellen.'),
      findsOneWidget,
    );
    final ansicht = t.state<BoardAnsichtState>(find.byType(BoardAnsicht));
    ansicht.widget.auswahl!.setzen({'n1'});
    await warten(t);
    expect(find.text('Notiz'), findsOneWidget);

    Future<BoardElement> element() async =>
        (await t.runAsync(() => daten.elemente(s.id).first))!.single;

    // Füllung wählen.
    await t.tap(find.bySemanticsLabel('fuellung:#4F6D8F'));
    await warten(t);
    expect((await element()).stil['fuellung'], '#4F6D8F');

    // Schrift wählen.
    await t.tap(find.bySemanticsLabel('schrift:newsreader'));
    await warten(t);
    expect((await element()).stil['schrift'], 'newsreader');

    // Schriftgröße eintippen und übernehmen.
    await t.enterText(
      find.descendant(
        of: find.bySemanticsLabel('schriftgroesse'),
        matching: find.byType(EditableText),
      ),
      '22',
    );
    await t.testTextInput.receiveAction(TextInputAction.done);
    await warten(t);
    expect((await element()).stil['schriftGroesse'], 22);

    // Als Standard für dieses Projekt.
    await t.ensureVisible(find.text('Als Standard festlegen'));
    await warten(t);
    await t.tap(find.text('Als Standard festlegen'));
    await warten(t);
    expect(find.text('Für dieses Projekt'), findsOneWidget);
    await t.tap(find.text('Für dieses Projekt'));
    await warten(t);
    final standard = await t.runAsync(
      () => daten.standardStil(ElementArt.notiz, p.id),
    );
    expect(standard, {
      'fuellung': '#4F6D8F',
      'schrift': 'newsreader',
      'schriftGroesse': 22,
    });
    expect(
      await t.runAsync(() => daten.standardStil(ElementArt.notiz, null)),
      isEmpty,
    );

    // Sperren: dann lässt es sich nicht löschen, und das Panel zeigt nur
    // noch das Entsperren.
    await t.ensureVisible(find.text('Gesperrt'));
    await warten(t);
    await t.tap(find.text('Gesperrt'));
    await warten(t);
    expect((await element()).stil['gesperrt'], true);
    ansicht.loeschen();
    await warten(t);
    expect((await element()).geloeschtAm, isNull);
    expect(find.bySemanticsLabel('fuellung:#4F6D8F'), findsNothing);
    await t.tap(find.text('Frei'));
    await warten(t);
    expect((await element()).stil.containsKey('gesperrt'), isFalse);

    // Mehrfachauswahl mit verschiedenen Füllungen: „gemischt“.
    await t.runAsync(
      () => daten.boardAnwenden(
        BoardOperation.anlegen([
          BoardElement(
            id: 'n2',
            seiteId: s.id,
            art: ElementArt.notiz,
            x: 300,
            y: 0,
            breite: 200,
            hoehe: 200,
            reihenfolge: 'b',
          ),
        ], jetzt: DateTime.now()),
      ),
    );
    await warten(t);
    ansicht.widget.auswahl!.setzen({'n1', 'n2'});
    await warten(t);
    expect(find.text('2 Elemente'), findsOneWidget);
    expect(find.text('gemischt'), findsWidgets);

    // Ausblenden über den Knopf in der Topbar.
    expect(nav.rechts, RechterReiter.einstellungen);
    await t.tap(find.byKey(const ValueKey('knopf:Einstellungen')));
    await warten(t);
    expect(nav.rechts, isNull);
    expect(find.byType(ErryAbschnitt).hitTestable(), findsNothing);

    semantik.dispose();
    await beenden(t, daten);
  });
}
