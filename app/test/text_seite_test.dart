import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry_core/erry_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_editor/super_editor.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Text-Seite: schreiben, speichern, Zeile zur Aufgabe', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Entwerfen')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
    ))!;
    nav.seiteOeffnen(p.id, s.id);
    await warten(t);
    expect(find.byType(SuperEditor), findsOneWidget);
    expect(find.textContaining('Schreib los'), findsOneWidget);

    final editor = t.widget<SuperEditor>(find.byType(SuperEditor)).editor;
    final zeile = editor.document.first;
    editor.execute([
      InsertTextRequest(
        documentPosition: DocumentPosition(
          nodeId: zeile.id,
          nodePosition: const TextNodePosition(offset: 0),
        ),
        textToInsert: 'Modell bauen',
        attributions: {},
      ),
    ]);
    await warten(t);
    expect(find.textContaining('Schreib los'), findsNothing);

    // Nach der Speicherpause liegt der Text in der Datenbank.
    await t.pump(const Duration(seconds: 1));
    await warten(t);
    await warten(t);
    final stand = (await t.runAsync(() => daten.textLesen(s.id)))!;
    expect(stand.dokument.klartext, 'Modell bauen');

    // ⌘⇧A macht die Zeile zur Aufgabe.
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyA);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await warten(t);
    await warten(t);
    final aufgaben = (await t.runAsync(() => daten.aufgaben(p.id).first))!;
    expect(aufgaben.single.titel, 'Modell bauen');
    expect(editor.document.first, isA<TaskNode>());
    expect(find.text('Aufgabe'), findsOneWidget);

    // Abhaken im Text hakt die Aufgabe ab.
    await t.tap(find.byKey(const ValueKey('textHaken:Modell bauen')));
    await warten(t);
    await warten(t);
    final nachher = (await t.runAsync(() => daten.aufgaben(p.id).first))!;
    expect(nachher.single.erledigt, isTrue);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
