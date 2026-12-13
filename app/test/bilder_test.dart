import 'dart:math' as math;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:erry/aktualisierung.dart';
import 'package:erry/beispiel.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rahmen_test.dart' show warten;

/// Screenshots ohne Bildschirm: rendert die App im Test und speichert PNGs
/// in build/bilder. Nützlich, wenn der Mac gesperrt ist und das
/// Prüfskript (flutter drive) keine Bilder bekommt.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final ordner = Directory('build/bilder')..createSync(recursive: true);

  Future<void> bild(WidgetTester t, GlobalKey k, String name) async {
    final rb = k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final png = (await t.runAsync(() async {
      final img = await rb.toImage(pixelRatio: 2);
      final daten = await img.toByteData(format: ui.ImageByteFormat.png);
      return daten!.buffer.asUint8List();
    }))!;
    File('${ordner.path}/$name.png').writeAsBytesSync(png);
  }

  for (final dunkel in [false, true]) {
    testWidgets('Bilder Text-Seite ${dunkel ? 'dunkel' : 'hell'}', (t) async {
      t.view.physicalSize = const Size(2400, 1500);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final daten = (await t.runAsync(
        () => ErryDaten.oeffnen(ErryDatenbank(NativeDatabase.memory())),
      ))!;
      final dienste = Dienste.ohneGoogle(daten);
      final nav = Navigation(dienste);
      final k = GlobalKey();

      late Seite s;
      late Projekt p;
      await t.runAsync(() async {
        final b = await daten.neuerBereich('Uni');
        p = await daten.neuesProjekt(b.id, 'Baukonstruktion', farbe: 2);
        await daten.neueSeite(p.id, SeitenArt.board, 'Details');
        s = await daten.neueSeite(p.id, SeitenArt.text, 'Vorlesung 3');
        final a = await daten.neueAufgabe(p.id, 'Detail 1:5 nachzeichnen');
        await daten.neueAufgabe(p.id, 'Literatur ausleihen');
        await daten.textSpeichern(
          s.id,
          TextDokument([
            const TextBlock(
              id: '1',
              art: BlockArt.ueberschrift1,
              text: 'Wandaufbauten im Bestand',
            ),
            const TextBlock(
              id: '2',
              art: BlockArt.absatz,
              text:
                  'Innendämmung ist im Bestand oft die einzige Möglichkeit, '
                  'wenn die Fassade erhalten bleiben soll. Entscheidend ist '
                  'der Tauwasserschutz.',
              marken: [Marke(MarkenArt.fett, 118, 133)],
            ),
            const TextBlock(
              id: '3',
              art: BlockArt.ueberschrift2,
              text: 'Systeme',
            ),
            const TextBlock(
              id: '4',
              art: BlockArt.punkt,
              text: 'Kapillaraktive Platten (Kalziumsilikat)',
            ),
            const TextBlock(
              id: '5',
              art: BlockArt.punkt,
              text: 'Mit Dampfbremse, raumseitig',
            ),
            const TextBlock(
              id: '6',
              art: BlockArt.punkt,
              text: 'Fugen dicht anschließen',
              einzug: 1,
            ),
            const TextBlock(
              id: '7',
              art: BlockArt.zitat,
              text: 'Erst das Feuchteproblem lösen, dann dämmen.',
            ),
            const TextBlock(
              id: '8',
              art: BlockArt.ueberschrift2,
              text: 'Bis nächste Woche',
            ),
            TextBlock(
              id: '9',
              art: BlockArt.checkbox,
              text: 'Detail 1:5 nachzeichnen',
              aufgabeId: a.id,
            ),
            const TextBlock(
              id: '10',
              art: BlockArt.checkbox,
              text: 'Skript Kapitel 4 lesen',
              erledigt: true,
            ),
            const TextBlock(id: '11', art: BlockArt.absatz),
          ]),
          basis: null,
        );
      });

      await t.pumpWidget(
        RepaintBoundary(
          key: k,
          child: ErryApp(
            dienste: dienste,
            navigation: nav,
            modus: dunkel ? Brightness.dark : Brightness.light,
          ),
        ),
      );
      nav.seiteOeffnen(p.id, s.id);
      await warten(t);
      await warten(t);
      await bild(t, k, 'text_seite_${dunkel ? 'dunkel' : 'hell'}');

      // Leere Seite mit Hinweis.
      final leer = (await t.runAsync(
        () => daten.neueSeite(p.id, SeitenArt.text, 'Notizen'),
      ))!;
      nav.seiteOeffnen(p.id, leer.id);
      await warten(t);
      await warten(t);
      await bild(t, k, 'text_leer_${dunkel ? 'dunkel' : 'hell'}');

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('Bilder Beispiel-Modus: Heute, Übersicht, Text, Panels', (
    t,
  ) async {
    t.view.physicalSize = const Size(2400, 1500);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final daten = (await t.runAsync(
      () => ErryDaten.oeffnen(ErryDatenbank(NativeDatabase.memory())),
    ))!;
    // Dieselben Daten wie im Beispiel-Modus der App.
    await t.runAsync(() => beispielDatenAnlegen(daten, DateTime.now()));
    final dienste = Dienste.ohneGoogle(daten);
    final nav = Navigation(dienste);
    final k = GlobalKey();
    final projekte = (await t.runAsync(() => daten.projekte().first))!;
    final e3 = projekte.firstWhere((p) => p.name == 'Entwerfen 3');
    final seiten = (await t.runAsync(() => daten.seiten(e3.id).first))!;

    await t.pumpWidget(
      RepaintBoundary(
        key: k,
        child: ErryApp(
          dienste: dienste,
          navigation: nav,
          modus: Brightness.light,
        ),
      ),
    );
    await warten(t);
    await warten(t);
    await bild(t, k, 'heute');

    // Update verfügbar (Windows): Knopf über dem Papierkorb.
    dienste.aktualisierung.zustandFuerTest = UpdateZustand.verfuegbar(
      UpdateAngebot(
        version: '0.5.0',
        adresse: Uri.https('github.com', '/x.exe'),
        groesse: 1,
      ),
    );
    await warten(t);
    await bild(t, k, 'update');
    dienste.aktualisierung.zustandFuerTest = const UpdateZustand.keins();
    await warten(t);

    nav.uebersicht(e3.id);
    await warten(t);
    await warten(t);
    await bild(t, k, 'uebersicht_termine');

    nav.seiteOeffnen(
      e3.id,
      seiten.firstWhere((s) => s.titel == 'Moodboard').id,
    );
    await warten(t);
    await warten(t);
    await warten(t);
    // Bilder werden im Hintergrund in echter Zeit dekodiert.
    final ansichtW = t.widget<BoardAnsicht>(find.byType(BoardAnsicht));
    final speicher = ansichtW.bilder!;
    final dateien = [
      for (final e in ansichtW.szene.elemente)
        if (e.art == ElementArt.bild) ?e.datei,
    ];
    expect(dateien, hasLength(3));
    // Das Grundriss-PDF liegt daneben (gerendert wird es nur in der App,
    // im Test fehlt die PDF-Bibliothek).
    expect(
      ansichtW.szene.elemente.where((e) => e.art == ElementArt.pdf),
      hasLength(1),
    );
    await t.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        final da = [for (final d in dateien) ?speicher.bild(d, 4000)];
        if (da.length == dateien.length) break;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await t.pump();
    expect(speicher.belegt, greaterThan(0), reason: 'Bilder geladen');
    await bild(t, k, 'board');

    // Eine Notiz auswählen: Rahmen, Griffe, Drehgriff.
    final ansicht = find.byType(BoardAnsicht);
    final kam = t.widget<BoardAnsicht>(ansicht).kamera;
    await t.tapAt(
      t.getTopLeft(ansicht) + kam.weltZuBild(const Offset(350, 535)),
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    await warten(t);
    await bild(t, k, 'board_auswahl');

    // Benannter Stil (PHASE-4.md, 6): speichern und zuweisen.
    await t.tap(find.byKey(const ValueKey('knopf:stil-speichern')));
    await warten(t);
    await t.enterText(find.byType(EditableText).last, 'Pinnwand-Notiz');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await warten(t);
    await bild(t, k, 'board_stil_dialog');
    await t.tap(find.text('Speichern'));
    await warten(t);
    await warten(t);
    await bild(t, k, 'board_stil');

    // Ziehen mit Einrasten: Hilfslinien und Abstände (PHASE-4.md, 1).
    final start =
        t.getTopLeft(ansicht) + kam.weltZuBild(const Offset(350, 535));
    final zug = await t.startGesture(start, kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 6; i++) {
      await zug.moveBy(const Offset(1, 5));
      await t.pump();
    }
    await warten(t);
    await bild(t, k, 'board_einrasten');
    await zug.up();
    await warten(t);
    // Zwei Notizen: Abschnitt „Anordnen“ im Panel.
    await t.tapAt(
      t.getTopLeft(ansicht) + kam.weltZuBild(const Offset(660, 535)),
      kind: PointerDeviceKind.mouse,
    );
    await t.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await t.tapAt(start, kind: PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await warten(t);
    await bild(t, k, 'board_anordnen');
    // ⌘G: die beiden Notizen als Gruppe (PHASE-4.md, 2).
    await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await t.sendKeyEvent(LogicalKeyboardKey.keyG);
    await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await warten(t);
    await bild(t, k, 'board_gruppe');
    await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await t.sendKeyEvent(LogicalKeyboardKey.keyG);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await warten(t);

    // Pfeil von Notiz zu Notiz: hängt an beiden (PHASE-4.md, 7).
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.sendKeyEvent(LogicalKeyboardKey.keyP);
    await warten(t);
    Offset bildPunkt(Offset w) => t.getTopLeft(ansicht) + kam.weltZuBild(w);
    {
      final z = await t.startGesture(
        bildPunkt(const Offset(365, 600)),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 1; i <= 10; i++) {
        await z.moveTo(
          Offset.lerp(
            bildPunkt(const Offset(365, 600)),
            bildPunkt(const Offset(660, 535)),
            i / 10,
          )!,
        );
        await t.pump();
      }
      await z.up();
      await warten(t);
      await warten(t);
    }
    await bild(t, k, 'board_verbinder');
    {
      final z = await t.startGesture(
        bildPunkt(const Offset(680, 545)),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await z.moveBy(const Offset(4, 14));
        await t.pump();
      }
      await z.up();
      await warten(t);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await warten(t);
    }
    await bild(t, k, 'board_verbinder_bewegt');
    for (var i = 0; i < 2; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
      await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await warten(t);
    }

    // Freihand: zwei Striche, einer wird radiert (PHASE-4.md, 8).
    await t.sendKeyEvent(LogicalKeyboardKey.keyS);
    await warten(t);
    Future<void> zeichnen(Offset start, double hub) async {
      final z = await t.startGesture(
        bildPunkt(start),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 1; i <= 40; i++) {
        await z.moveTo(
          bildPunkt(start + Offset(i * 12.0, hub * math.sin(i / 4))),
        );
        await t.pump();
      }
      await z.up();
      await warten(t);
    }

    await zeichnen(const Offset(380, 760), 40);
    await zeichnen(const Offset(380, 860), 25);
    await warten(t);
    await bild(t, k, 'board_freihand');
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warten(t);
    await t.tapAt(
      bildPunkt(const Offset(380, 860)),
      kind: PointerDeviceKind.mouse,
    );
    await warten(t);
    await warten(t);
    await bild(t, k, 'board_radiert');
    for (var i = 0; i < 3; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
      await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await warten(t);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.keyV);
    await warten(t);

    // Rahmen um die Notizen aufziehen (PHASE-4.md, 3).
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.sendKeyEvent(LogicalKeyboardKey.keyF);
    await warten(t);
    final von = t.getTopLeft(ansicht) + kam.weltZuBild(const Offset(280, 420));
    final rahmenZug = await t.startGesture(von, kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 8; i++) {
      await rahmenZug.moveTo(von + Offset(40.0 * i, 30.0 * i));
      await t.pump();
    }
    await rahmenZug.up();
    await warten(t);
    await warten(t);
    await bild(t, k, 'board_rahmen');
    await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await warten(t);

    // Nichts ausgewählt: Ebenen-Liste im Panel (PHASE-4.md, 5).
    await t.tap(find.byKey(const ValueKey('knopf:neue-ebene')));
    await warten(t);
    await t.tap(find.byKey(const ValueKey('knopf:sichtbar:Ebene 1')));
    await warten(t);
    await bild(t, k, 'board_ebenen');
    for (var i = 0; i < 2; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.meta);
      await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await t.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await warten(t);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await warten(t);

    nav
      ..aufklappen(e3.id)
      ..seiteOeffnen(
        e3.id,
        seiten.firstWhere((s) => s.titel == 'Recherche').id,
      );
    await warten(t);
    await warten(t);
    await bild(t, k, 'recherche');

    await t.tap(find.byKey(const ValueKey('knopf:Termine')));
    await warten(t);
    await warten(t);
    await bild(t, k, 'termin_panel');
    await t.tap(find.byKey(const ValueKey('termine-schliessen')));
    await warten(t);

    nav.suche();
    await warten(t);
    await warten(t);
    await warten(t);
    await bild(t, k, 'schnellsuche_leer');
    await t.enterText(find.byKey(const ValueKey('feld:Suche')), 'terrazzo');
    await t.pump(const Duration(milliseconds: 100));
    await warten(t);
    await warten(t);
    await warten(t);
    await bild(t, k, 'schnellsuche');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await warten(t);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
