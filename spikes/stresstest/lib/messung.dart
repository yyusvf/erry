import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'bildcache.dart';
import 'board.dart';
import 'szene.dart';

/// Ergebnis eines Durchlaufs (PHASE-0.md, Schritt 4).
class Ergebnis {
  Ergebnis(this.glas);

  final bool glas;
  double budgetMs = 16.7;
  double hz = 60;
  int ladenMs = 0;
  int pdfScharfMs = 0;
  int maxSpeicherMb = 0;
  Map<String, Map<String, num>> phasen = {};

  Map<String, Object> get json => {
    'glas': glas,
    'plattform': Platform.operatingSystem,
    'hz': hz,
    'budgetMs': budgetMs,
    'ladenMs': ladenMs,
    'pdfScharfMs': pdfScharfMs,
    'maxSpeicherMb': maxSpeicherMb,
    'phasen': phasen,
  };

  String get text {
    final b = StringBuffer()
      ..writeln(glas ? 'Mit Glas' : 'Ohne Glas')
      ..writeln(
        'Bildschirm ${hz.round()} Hz, Budget ${budgetMs.toStringAsFixed(1)} ms',
      );
    for (final p in phasen.entries) {
      b.writeln(
        '${p.key}: ${p.value['imBudgetProzent']} % im Budget · '
        'p95 ${p.value['p95Ms']} ms · ${p.value['bilder']} Bilder',
      );
    }
    b
      ..writeln('Board steht nach $ladenMs ms')
      ..writeln('PDF scharf nach $pdfScharfMs ms')
      ..writeln('Speicher max. $maxSpeicherMb MB');
    return b.toString();
  }
}

/// Fährt eine feste Kamerafahrt ab und misst Bildrate und Speicher.
class Messung {
  Messung({
    required this.szene,
    required this.cache,
    required this.kamera,
    required this.groesse,
  });

  final Szene szene;
  final BildCache cache;
  final Kamera kamera;
  final Size Function() groesse;

  final List<ui.FrameTiming> _timings = [];
  Timer? _speicherTimer;
  int _maxRss = 0;

  Future<Ergebnis> starten({required bool glas}) async {
    final e = Ergebnis(glas);
    final displays = WidgetsBinding.instance.platformDispatcher.displays;
    e.hz = displays.isEmpty ? 60 : displays.first.refreshRate;
    e.budgetMs = 1000 / e.hz;
    _maxRss = ProcessInfo.currentRss;
    _speicherTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _maxRss = math.max(_maxRss, ProcessInfo.currentRss);
    });

    // 1) Board steht: Cache leeren, Übersicht über Fotos, warten bis geladen.
    cache.leeren();
    kamera.setzen(const Offset(20, 20), 0.18);
    e.ladenMs = await _wartenBisGeladen();

    // 2) Verschieben über die Fotos.
    await _phase(e, 'Verschieben', const Duration(seconds: 8), (t) {
      kamera.setzen(Offset(20 - t * 4000 * 0.45, 20 - t * 1200 * 0.45), 0.45);
    });

    // 3) Zoomen: von ganz weit weg bis nah heran und zurück.
    final mitte = Offset(groesse().width / 2, groesse().height / 2);
    const ziel = Offset(4600, 2600); // Weltpunkt mitten in den Fotos
    await _phase(e, 'Zoomen', const Duration(seconds: 8), (t) {
      final w = t < 0.5 ? t * 2 : (1 - t) * 2;
      final z = 0.03 * math.pow(3.0 / 0.03, w);
      kamera.setzen(mitte - ziel * z.toDouble(), z.toDouble());
    });

    // 4) PDF scharf: nah an eine Planseite springen.
    final seite = szene.elemente.firstWhere((x) => x.art == Art.pdf);
    const z = 2.5;
    kamera.setzen(mitte - seite.rect.center * z, z);
    e.pdfScharfMs = await _wartenBisGeladen();

    _speicherTimer?.cancel();
    e.maxSpeicherMb = (_maxRss / (1024 * 1024)).round();
    return e;
  }

  Future<int> _wartenBisGeladen() async {
    final sw = Stopwatch()..start();
    // Ein Bild abwarten, damit die Anfragen gestellt sind.
    await SchedulerBinding.instance.endOfFrame;
    await SchedulerBinding.instance.endOfFrame;
    while (cache.offen > 0 && sw.elapsed < const Duration(seconds: 30)) {
      await Future<void>.delayed(const Duration(milliseconds: 8));
    }
    return sw.elapsedMilliseconds;
  }

  Future<void> _phase(
    Ergebnis e,
    String name,
    Duration dauer,
    void Function(double t) bewegen,
  ) async {
    _timings.clear();
    void sammeln(List<ui.FrameTiming> t) => _timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(sammeln);
    final ende = Completer<void>();
    final sw = Stopwatch()..start();
    late final Ticker ticker;
    ticker = Ticker((_) {
      final t = (sw.elapsedMicroseconds / dauer.inMicroseconds).clamp(0.0, 1.0);
      bewegen(t);
      if (t >= 1) {
        ticker.stop();
        ende.complete();
      }
    })..start();
    await ende.future;
    ticker.dispose();
    // Letzte Timings abholen.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    SchedulerBinding.instance.removeTimingsCallback(sammeln);

    // Ein Bild ist im Budget, wenn Aufbau und Zeichnen je in das Budget passen
    // (beide laufen parallel in getrennten Threads).
    final werte = [
      for (final t in _timings)
        math.max(
              t.buildDuration.inMicroseconds,
              t.rasterDuration.inMicroseconds,
            ) /
            1000,
    ]..sort();
    if (werte.isEmpty) return;
    final imBudget = werte.where((w) => w <= e.budgetMs).length;
    double p(double q) =>
        werte[math.min(werte.length - 1, (werte.length * q).floor())];
    e.phasen[name] = {
      'bilder': werte.length,
      'imBudgetProzent': (imBudget / werte.length * 100).round(),
      'p50Ms': double.parse(p(0.5).toStringAsFixed(1)),
      'p95Ms': double.parse(p(0.95).toStringAsFixed(1)),
      'p99Ms': double.parse(p(0.99).toStringAsFixed(1)),
      'maxMs': double.parse(werte.last.toStringAsFixed(1)),
    };
  }

  static Future<void> speichern(Directory ordner, List<Ergebnis> e) async {
    final f = File('${ordner.path}/messung.json');
    await f.writeAsString(
      const JsonEncoder.withIndent('  ').convert([for (final x in e) x.json]),
    );
    // Auch auf die Konsole, damit es im Protokoll steht.
    debugPrint('ERRY_MESSUNG ${jsonEncode([for (final x in e) x.json])}');
  }
}
