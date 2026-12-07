import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/text/medien.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_editor/super_editor.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Bilder, Links und Dateien in Text-Seiten (PHASE-3.md, Schritt 4).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> taste(WidgetTester t, LogicalKeyboardKey k) async {
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(k);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  }

  testWidgets(
    'Text-Seite: Medien zeigen, Link mit ⌘V, mit Griffen verkleinern',
    (t) async {
      final (daten, nav) = await starten(t);
      final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
      final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'Statik')))!;
      final s = (await t.runAsync(
        () => daten.neueSeite(p.id, SeitenArt.text, 'Vorlesung'),
      ))!;
      await warten(t);
      await t.runAsync(() async {
        final foto = await daten.dateiAblegen(
          Uint8List.fromList([1, 2]),
          'jpg',
        );
        final pdf = await daten.dateiAblegen(Uint8List.fromList([3, 4]), 'pdf');
        await daten.textSpeichern(
          s.id,
          TextDokument([
            const TextBlock(id: 'a', art: BlockArt.absatz, text: 'Tragwerk'),
            TextBlock(
              id: 'b',
              art: BlockArt.bild,
              text: 'Tafel.jpg',
              datei: foto,
              angaben: const {'breite': 800, 'hoehe': 600},
            ),
            const TextBlock(
              id: 'c',
              art: BlockArt.link,
              text: 'https://www.archdaily.com/1/haus',
              angaben: {'titel': 'Haus am See', 'linkStand': 'fertig'},
            ),
            TextBlock(
              id: 'd',
              art: BlockArt.datei,
              text: 'Skript.pdf',
              datei: pdf,
              angaben: const {'bytes': 3000},
            ),
            const TextBlock(id: 'e', art: BlockArt.absatz),
          ]),
          basis: null,
        );
      });
      nav.seiteOeffnen(p.id, s.id);
      for (var i = 0; i < 3; i++) {
        await warten(t);
      }
      expect(
        find.byKey(const ValueKey('textMedium:Tafel.jpg')),
        findsOneWidget,
      );
      expect(find.text('Haus am See'), findsOneWidget);
      expect(find.text('archdaily.com'), findsOneWidget);
      expect(find.text('Skript.pdf'), findsOneWidget);
      expect(find.text('PDF · 2,9 KB'), findsOneWidget);
      final editor = t.widget<SuperEditor>(find.byType(SuperEditor)).editor;
      expect(editor.document.nodeCount, 5);

      // ⌘V mit einem Link in der leeren letzten Zeile: Link-Karte.
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? {'text': 'https://erry.de/notiz'}
            : null,
      );
      await taste(t, LogicalKeyboardKey.keyV);
      for (var i = 0; i < 3; i++) {
        await warten(t);
      }
      expect(
        find.byKey(const ValueKey('textMedium:https://erry.de/notiz')),
        findsOneWidget,
      );

      // Bild mit dem Eckgriff auf etwa die halbe Breite ziehen.
      final bild = find.byKey(const ValueKey('textMedium:Tafel.jpg'));
      final volleBreite = t.getSize(bild).width;
      final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
      await maus.addPointer(location: t.getCenter(bild));
      await maus.moveTo(t.getCenter(bild));
      await warten(t);
      final ecke = find.byKey(const ValueKey('bildGriff:ecke'));
      expect(ecke, findsOneWidget);
      await maus.down(t.getCenter(ecke));
      for (var i = 0; i < 10; i++) {
        await maus.moveBy(Offset(-volleBreite / 20, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await maus.up();
      await warten(t);
      expect(t.getSize(bild).width, lessThan(volleBreite * 0.6));
      await maus.removePointer();

      // Gespeichert im eigenen Format, Markdown mit Verweisen.
      await t.pump(const Duration(seconds: 1));
      await warten(t);
      await warten(t);
      final stand = (await t.runAsync(() => daten.textLesen(s.id)))!;
      final arten = [for (final b in stand.dokument.bloecke) b.art];
      expect(arten, contains(BlockArt.bild));
      expect(
        stand.dokument.bloecke.where((b) => b.art == BlockArt.link),
        hasLength(2),
      );
      expect(
        stand.dokument.bloecke.firstWhere((b) => b.art == BlockArt.bild).anteil,
        closeTo(0.5, 0.05),
      );
      expect(stand.dokument.markdown, contains('[Haus am See]('));
      expect(editor.document.whereType<MedienKnoten>(), hasLength(4));
      expect(t.takeException(), isNull);
      await beenden(t, daten);
    },
  );

  testWidgets('Aus dem Eingang in eine Text-Seite ziehen, ⌘Z', (t) async {
    final (daten, nav) = await starten(t);
    final b = (await t.runAsync(() => daten.neuerBereich('Uni')))!;
    final p = (await t.runAsync(() => daten.neuesProjekt(b.id, 'E')))!;
    final s = (await t.runAsync(
      () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
    ))!;
    await warten(t);
    await t.runAsync(
      () => daten.eingangHinzufuegen(
        art: EingangArt.link,
        inhalt: 'https://www.archdaily.com/1/haus',
        angaben: {'titel': 'Haus am See', 'linkStand': 'fertig'},
      ),
    );
    await warten(t);
    nav.seiteOeffnen(p.id, s.id);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    nav.eingangSpalteUmschalten();
    await warten(t);
    final karte = find.byKey(
      const ValueKey('eingang:https://www.archdaily.com/1/haus'),
    );
    final ziel = t.getCenter(find.byType(SuperEditor));
    final g = await t.startGesture(t.getCenter(karte));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveTo(ziel, timeStamp: const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveTo(ziel + const Offset(5, 5));
    await t.pump();
    await g.up();
    for (var i = 0; i < 4; i++) {
      await warten(t);
    }
    Future<int> offen() async =>
        (await t.runAsync(() => daten.eingang().first))!.length;
    final editor = t.widget<SuperEditor>(find.byType(SuperEditor)).editor;
    final knoten = editor.document.whereType<MedienKnoten>().single;
    expect(knoten.block.titel, 'Haus am See');
    expect(await offen(), 0);

    // ⌘Z: Karte weg, Eintrag wieder im Eingang.
    await taste(t, LogicalKeyboardKey.keyZ);
    for (var i = 0; i < 3; i++) {
      await warten(t);
    }
    expect(editor.document.whereType<MedienKnoten>(), isEmpty);
    expect(await offen(), 1);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });
}
