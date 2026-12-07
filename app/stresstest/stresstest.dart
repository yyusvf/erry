import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift_flutter/drift_flutter.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:erry/dienste.dart';
import 'package:erry/main.dart';
import 'package:erry/navigation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';

import 'stress_daten.dart';

/// Stresstest mit der echten Board-Engine (PHASE-2.md, Schritt 10):
/// legt das Stress-Board an (KONZEPT.md, 6), öffnet es wie die App,
/// verschiebt und zoomt automatisch und misst jedes Bild.
///
/// Starten im Ordner `app`:
///   flutter run --profile -d macos -t stresstest/stresstest.dart
///
/// Eigene Datenbank „erry_stress“ und eigener Dateiordner `stress` im
/// App-Ordner: deine echten Daten bleiben unberührt. Ergebnis als JSON in
/// `stress/ergebnis.json` und in der Ausgabe nach „STRESS-ERGEBNIS“.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final basis = Directory(
    '${(await getApplicationSupportDirectory()).path}/stress',
  );
  final quellen = StressDaten(Directory('${basis.path}/quellen'));
  await quellen.vorbereiten((t) => stdout.writeln('Vorbereiten: $t'));

  final db = ErryDatenbank(driftDatabase(name: 'erry_stress'));
  for (final t in db.allTables) {
    await db.customStatement('DELETE FROM ${t.actualTableName}');
  }
  final daten = await ErryDaten.oeffnen(
    db,
    namensVorschlag: 'stress',
    dateiOrdner: Directory('${basis.path}/dateien'),
  );
  final (projekt, seite) = await _boardAnlegen(daten, quellen);
  final dienste = Dienste.messung(daten);
  final nav = Navigation(dienste);
  runApp(ErryApp(dienste: dienste, navigation: nav));
  await _bilder(20);
  // Fenster wie beim Stresstest in Phase 0 (PHASE-0.md, Schritt 4); das
  // Fenster ist erst greifbar, wenn die App läuft.
  final f = WindowManager.instance.getCurrent();
  stdout.writeln('Fenster gefunden: ${f != null}');
  f
    ?..setSize(const Size(1800, 1100).toNative(), false)
    ..center();
  await _bilder(30);

  final ergebnis = await _messen(nav, projekt, seite);
  final json = const JsonEncoder.withIndent('  ').convert(ergebnis);
  await File('${basis.path}/ergebnis.json').writeAsString(json);
  stdout
    ..writeln('STRESS-ERGEBNIS')
    ..writeln(json);
  await db.close();
  exit(0);
}

/// 1000 Elemente: 300 Fotos, 80 Planseiten, dazu Notizen, Texte, Formen;
/// seit PHASE-3.md, Schritt 6 zusätzlich 100 Link- und 100 Datei-Karten.
const _anzahl = 1200;

Future<(String, String)> _boardAnlegen(
  ErryDaten daten,
  StressDaten quellen,
) async {
  final b = await daten.neuerBereich('Stress');
  final p = await daten.neuesProjekt(b.id, 'Stress-Board');
  final s = await daten.neueSeite(p.id, SeitenArt.board, 'Stress-Board');
  final plan = await daten.dateiAblegen(
    await quellen.plansatz.readAsBytes(),
    'pdf',
  );
  final elemente = <BoardElement>[];
  var reihenfolge = 'a';
  BoardElement neu(
    ElementArt art,
    Offset ort,
    Size groesse, {
    String inhalt = '',
    String? datei,
    Map<String, Object?> stil = const {},
  }) {
    reihenfolge = zwischen(reihenfolge, null);
    return BoardElement(
      id: neueId(),
      seiteId: s.id,
      art: art,
      x: ort.dx,
      y: ort.dy,
      breite: groesse.width,
      hoehe: groesse.height,
      reihenfolge: reihenfolge,
      inhalt: inhalt,
      datei: datei,
      stil: stil,
    );
  }

  // Raster aus Zellen 560 × 440; jede Zeile 30 Zellen.
  Offset zelle(int i) => Offset((i % 30) * 560.0, (i ~/ 30) * 440.0);
  var i = 0;
  for (var f = 0; f < StressDaten.fotos; f++, i++) {
    final datei = await daten.dateiAblegen(
      await quellen.foto(f).readAsBytes(),
      'jpg',
    );
    elemente.add(
      neu(
        ElementArt.bild,
        zelle(i),
        const Size(480, 360),
        inhalt: 'Foto $f',
        datei: datei,
      ),
    );
  }
  for (var k = 0; k < StressDaten.planSeiten; k++, i++) {
    elemente.add(
      neu(
        ElementArt.pdf,
        zelle(i),
        const Size(842, 595),
        inhalt: 'Plansatz · Seite ${k + 1}',
        datei: plan,
        stil: {'seite': k},
      ),
    );
  }
  final z = math.Random(7);
  while (elemente.length < 1000) {
    final art = switch (i % 3) {
      0 => ElementArt.notiz,
      1 => ElementArt.text,
      _ => ElementArt.form,
    };
    elemente.add(switch (art) {
      ElementArt.notiz => neu(
        art,
        zelle(i),
        const Size(220, 220),
        inhalt: 'Notiz $i: Licht, Material, Maße prüfen',
      ),
      ElementArt.text => neu(
        art,
        zelle(i),
        const Size(400, 60),
        inhalt: 'Überschrift $i',
        stil: {'schriftGroesse': 28 + z.nextInt(20)},
      ),
      _ => neu(
        art,
        zelle(i),
        Size(120 + z.nextDouble() * 300, 80 + z.nextDouble() * 250),
        inhalt: i.isEven ? 'rechteck' : 'ellipse',
      ),
    });
    i++;
  }
  // Link-Karten mit Vorschaubild (Fotos aus dem Stress-Board) und
  // Datei-Karten ohne Quick-Look-Vorschau (unbekannte Formate).
  for (var l = 0; l < 100; l++, i++) {
    final bild = await daten.dateiAblegen(
      await quellen.foto(l % StressDaten.fotos).readAsBytes(),
      'jpg',
    );
    elemente.add(
      neu(
        ElementArt.link,
        zelle(i),
        ErryBoard.linkGroesse,
        inhalt: 'https://www.archdaily.com/$l/projekt',
        datei: bild,
        stil: {
          ElementStil.titel: 'Referenzprojekt $l: Holzbau am See',
          ElementStil.beschreibung:
              'Wohnhaus mit Brettsperrholz, Lehmputz '
              'und großen Öffnungen zum Wasser.',
          ElementStil.linkStand: 'fertig',
        },
      ),
    );
  }
  for (var d = 0; d < 100; d++, i++) {
    final endung = const ['dwg', 'skp', '3dm', 'ifc'][d % 4];
    final datei = await daten.dateiAblegen(
      Uint8List.fromList(utf8.encode('Stress-Datei $d')),
      endung,
    );
    elemente.add(
      neu(
        ElementArt.datei,
        zelle(i),
        ErryBoard.dateiGroesse,
        inhalt: 'Plan_$d.$endung',
        datei: datei,
        stil: {ElementStil.bytes: 1000000 + d * 37000},
      ),
    );
  }
  await daten.boardAnwenden(
    BoardOperation.anlegen(elemente, jetzt: DateTime.now()),
  );
  return (p.id, s.id);
}

Future<void> _bilder(int n) async {
  for (var i = 0; i < n; i++) {
    SchedulerBinding.instance.scheduleFrame();
    await SchedulerBinding.instance.endOfFrame;
  }
}

BoardAnsichtState? _ansicht() {
  BoardAnsichtState? gefunden;
  void suchen(Element e) {
    if (gefunden != null) return;
    if (e is StatefulElement && e.state is BoardAnsichtState) {
      gefunden = e.state as BoardAnsichtState;
      return;
    }
    e.visitChildren(suchen);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(suchen);
  return gefunden;
}

Future<Map<String, Object?>> _messen(
  Navigation nav,
  String projekt,
  String seite,
) async {
  final hz = ui.PlatformDispatcher.instance.views.first.display.refreshRate;
  final budget = 1000 / hz;

  // Zeit, bis das Board steht.
  final uhr = Stopwatch()..start();
  nav.seiteOeffnen(projekt, seite);
  BoardAnsichtState? a;
  while (uhr.elapsed < const Duration(seconds: 20)) {
    await _bilder(1);
    a = _ansicht();
    if (a != null && a.widget.szene.elemente.length == _anzahl) break;
  }
  await _bilder(1);
  final steht = uhr.elapsedMilliseconds;
  if (a == null) throw StateError('Board nicht gefunden');
  final k = a.widget.kamera;
  if (!a.mounted) throw StateError('Board nicht mehr da');
  final groesse = (a.context.findRenderObject()! as RenderBox).size;
  final mitte = groesse.center(Offset.zero);
  // Erst einmal alles laden lassen, wie nach dem Öffnen.
  await _bilder(120);

  Future<Map<String, Object?>> phase(
    String name,
    Duration dauer,
    void Function(double t) bewegen,
  ) async {
    final zeiten = <ui.FrameTiming>[];
    void sammeln(List<ui.FrameTiming> t) => zeiten.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(sammeln);
    final u = Stopwatch()..start();
    while (u.elapsed < dauer) {
      bewegen(u.elapsedMicroseconds / dauer.inMicroseconds);
      await _bilder(1);
    }
    await _bilder(10);
    SchedulerBinding.instance.removeTimingsCallback(sammeln);
    final ms = [
      for (final f in zeiten)
        math.max(
              f.buildDuration.inMicroseconds,
              f.rasterDuration.inMicroseconds,
            ) /
            1000,
    ]..sort();
    double q(double p) =>
        ms.isEmpty ? 0 : ms[math.min(ms.length - 1, (ms.length * p).floor())];
    final imBudget = ms.where((m) => m <= budget).length;
    stdout.writeln(
      '$name: ${ms.length} Bilder, p95 ${q(0.95).toStringAsFixed(1)} ms',
    );
    return {
      'bilder': ms.length,
      'imBudgetProzent': ms.isEmpty
          ? 0
          : (100 * imBudget / ms.length).toStringAsFixed(1),
      'p50ms': q(0.5).toStringAsFixed(2),
      'p95ms': q(0.95).toStringAsFixed(2),
      'p99ms': q(0.99).toStringAsFixed(2),
      'maxms': (ms.isEmpty ? 0 : ms.last).toStringAsFixed(1),
    };
  }

  // Verschieben: bei 25 % quer über das ganze Board und zurück.
  final ganz = a.widget.szene.gesamt!;
  Offset panFuer(Offset welt, double zoom) => mitte - welt * zoom;
  final verschieben = await phase('Verschieben', const Duration(seconds: 6), (
    t,
  ) {
    final s = math.sin(t * math.pi);
    final welt = Offset(
      ganz.left + ganz.width * (0.1 + 0.8 * s),
      ganz.top + ganz.height * (0.2 + 0.6 * t),
    );
    k.setzen(panFuer(welt, 0.25), 0.25);
  });
  // Zoomen: von „alles“ bis 400 % und zurück, um eine Ecke mit Fotos.
  final ziel = Offset(ganz.left + 1200, ganz.top + 600);
  final zoomen = await phase('Zoomen', const Duration(seconds: 6), (t) {
    final s = (1 - math.cos(t * 2 * math.pi)) / 2;
    final z = math.exp(math.log(0.05) + (math.log(4) - math.log(0.05)) * s);
    k.setzen(panFuer(ziel, z), z);
  });

  // PDF scharf nach dem Hineinzoomen: eine Planseite bei 300 %.
  final pdf = a.widget.szene.elemente.firstWhere(
    (e) => e.art == ElementArt.pdf,
  );
  k.setzen(panFuer(Offset(pdf.x + 300, pdf.y + 200), 3), 3);
  final pdfUhr = Stopwatch()..start();
  final pdfs = a.widget.pdfs!;
  await _bilder(2);
  while (!pdfs.ruhig && pdfUhr.elapsed < const Duration(seconds: 10)) {
    await _bilder(1);
  }
  final pdfScharf = pdfUhr.elapsedMilliseconds;

  return {
    'datum': DateTime.now().toIso8601String(),
    'bildschirmHz': hz,
    'budgetMs': budget.toStringAsFixed(1),
    'fenster': '${groesse.width.round()} × ${groesse.height.round()}',
    'boardStehtMs': steht,
    'verschieben': verschieben,
    'zoomen': zoomen,
    'pdfScharfMs': pdfScharf,
    'speicherMB': (ProcessInfo.currentRss / (1 << 20)).round(),
    'speicherHoechstMB': (ProcessInfo.maxRss / (1 << 20)).round(),
    'bilderBelegtMB': (a.widget.bilder!.belegt / (1 << 20)).round(),
    'pdfsBelegtMB': (pdfs.belegt / (1 << 20)).round(),
  };
}
