import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:erry/datum.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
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

  testWidgets('Bilder Heute und Übersicht mit Terminen', (t) async {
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
    final heute = tag(DateTime.now());
    DateTime um(int tage, int h, [int m = 0]) =>
        heute.add(Duration(days: tage, hours: h, minutes: m));
    late Projekt e3;
    late Seite s;
    await t.runAsync(() async {
      final uni = await daten.neuerBereich('Uni');
      final leben = await daten.neuerBereich('Leben');
      e3 = await daten.neuesProjekt(uni.id, 'Entwerfen 3', farbe: 0);
      final bk = await daten.neuesProjekt(uni.id, 'Baukonstruktion', farbe: 2);
      final gym = await daten.neuesProjekt(leben.id, 'Gym', farbe: 4);
      s = await daten.neueSeite(e3.id, SeitenArt.board, 'Moodboard');
      await daten.neueSeite(e3.id, SeitenArt.text, 'Recherche');
      await daten.neueRegel(e3.id, stichworte: ['Entwerfen', 'Korrektur']);
      await daten.neueRegel(bk.id, stichworte: ['Baukon']);
      await daten.neueRegel(gym.id, kalender: 'Privat', stichworte: ['Gym']);
      final a1 = await daten.neueAufgabe(e3.id, 'Grundriss 1:50');
      await daten.speichernAufgabe(
        a1.kopie(faelligAm: heute.subtract(const Duration(days: 1))),
      );
      final a2 = await daten.neueAufgabe(e3.id, 'Collage Material');
      await daten.speichernAufgabe(a2.kopie(geplantFuer: heute));
      final a3 = await daten.neueAufgabe(bk.id, 'Detail 1:5 nachzeichnen');
      await daten.speichernAufgabe(
        a3.kopie(faelligAm: heute.add(const Duration(days: 2))),
      );
      final a4 = await daten.neueAufgabe(gym.id, 'Trainingsplan anpassen');
      await daten.speichernAufgabe(a4.kopie(geplantFuer: heute));
      await daten.termineSpiegeln(
        [
          Termin(
            id: '1',
            titel: 'Baukon Vorlesung',
            start: um(0, 8, 15),
            ende: um(0, 9, 45),
            ort: 'Hörsaal 2',
            kalender: 'Uni',
          ),
          Termin(
            id: '2',
            titel: 'Korrektur Entwerfen',
            start: um(0, 14),
            ende: um(0, 16),
            ort: 'Atelier',
            kalender: 'Uni',
          ),
          Termin(
            id: '3',
            titel: 'Gym',
            start: um(0, 19),
            ende: um(0, 20, 30),
            kalender: 'Privat',
          ),
          Termin(
            id: '4',
            titel: 'Entwerfen Plenum',
            start: um(1, 10),
            ende: um(1, 12),
            kalender: 'Uni',
          ),
          Termin(
            id: '5',
            titel: 'Geburtstag Lea',
            start: um(3, 0),
            ende: um(4, 0),
            ganztaegig: true,
            kalender: 'Privat',
          ),
          Termin(
            id: '6',
            titel: 'Korrektur Entwerfen',
            start: um(7, 14),
            ende: um(7, 16),
            kalender: 'Uni',
          ),
        ],
        von: heute,
        bis: heute.add(const Duration(days: 56)),
      );
    });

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

    nav.uebersicht(e3.id);
    await warten(t);
    await warten(t);
    await bild(t, k, 'uebersicht_termine');

    nav.seiteOeffnen(e3.id, s.id);
    await warten(t);
    await t.tap(find.byKey(const ValueKey('knopf:Termine')));
    await warten(t);
    await warten(t);
    await bild(t, k, 'termin_panel');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
