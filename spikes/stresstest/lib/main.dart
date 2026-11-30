import 'dart:io' show Platform;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'bildcache.dart';
import 'board.dart';
import 'daten.dart';
import 'messung.dart';
import 'szene.dart';

/// Phase 0, Schritt 4: Board-Stresstest (docs/PHASE-0.md).
/// Wird nicht in die eigentliche App übernommen.
const bool automatisch = bool.fromEnvironment('ERRY_AUTO');

void main() => runApp(const StressApp());

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Erry Stresstest',
    color: ErryColors.light.text1,
    debugShowCheckedModeBanner: false,
    builder: (context, _) => ErryThemeScope(
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: ErryText.oberflaeche.copyWith(
            color: ErryTheme.of(context).text1,
          ),
          child: const StressSeite(),
        ),
      ),
    ),
  );
}

class StressSeite extends StatefulWidget {
  const StressSeite({super.key});

  @override
  State<StressSeite> createState() => _StressSeiteState();
}

class _StressSeiteState extends State<StressSeite> {
  Testdaten? _daten;
  Szene? _szene;
  BildCache? _cache;
  final _kamera = Kamera();
  double _fortschritt = 0;
  String _status = 'Starte …';
  bool _glas = true;
  bool _misst = false;
  final List<Ergebnis> _ergebnisse = [];
  final _boardSchluessel = GlobalKey();

  @override
  void initState() {
    super.initState();
    _vorbereiten();
  }

  Future<void> _vorbereiten() async {
    final d = await Testdaten.oeffnen();
    if (!d.vorhanden) {
      await d.erzeugen((f, s) {
        if (mounted) {
          setState(() {
            _fortschritt = f;
            _status = s;
          });
        }
      });
    }
    // Speicherbudget für Bilder: iPhone knapp, Desktop großzügiger.
    final budget = (Platform.isIOS ? 250 : 700) * 1024 * 1024;
    final cache = BildCache(d, budgetBytes: budget);
    await cache.pdfOeffnen();
    setState(() {
      _daten = d;
      _szene = Szene();
      _cache = cache;
    });
    if (automatisch) {
      await Future<void>.delayed(const Duration(seconds: 1));
      await _messen(beide: true);
    }
  }

  Future<void> _messen({bool beide = false}) async {
    final szene = _szene, cache = _cache, daten = _daten;
    if (szene == null || cache == null || daten == null || _misst) return;
    setState(() => _misst = true);
    final m = Messung(
      szene: szene,
      cache: cache,
      kamera: _kamera,
      groesse: () => _boardSchluessel.currentContext?.size ?? Size.zero,
    );
    final laeufe = beide ? [false, true] : [_glas];
    final neu = <Ergebnis>[];
    for (final glas in laeufe) {
      setState(() => _glas = glas);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      neu.add(await m.starten(glas: glas));
    }
    await Messung.speichern(daten.ordner, neu);
    setState(() {
      _ergebnisse
        ..clear()
        ..addAll(neu);
      _misst = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final szene = _szene, cache = _cache;
    if (szene == null || cache == null) {
      return ColoredBox(
        color: c.flaeche,
        child: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Testdaten werden erzeugt', style: ErryText.seitentitel),
                const SizedBox(height: ErrySpace.x2),
                Text(
                  'Einmalig: 300 Fotos und ein Plansatz mit 80 Seiten. '
                  'Das dauert einige Minuten.',
                  style: ErryText.oberflaeche.copyWith(color: c.text2),
                ),
                const SizedBox(height: ErrySpace.x4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    height: 4,
                    child: Stack(
                      children: [
                        Positioned.fill(child: ColoredBox(color: c.hover)),
                        FractionallySizedBox(
                          widthFactor: _fortschritt,
                          child: ColoredBox(color: c.text2),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: ErrySpace.x2),
                Text(_status, style: ErryText.klein.copyWith(color: c.text3)),
              ],
            ),
          ),
        ),
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          key: _boardSchluessel,
          child: StressBoard(szene: szene, cache: cache, kamera: _kamera),
        ),
        if (_glas) ...[
          // Glas wie im Prototyp: Werkzeugpalette und Aufgaben-Panel.
          Positioned(
            left: 0,
            right: 0,
            bottom: ErrySpace.x4,
            child: Center(
              child: ErryGlass(
                child: SizedBox(
                  width: 220,
                  height: 40,
                  child: Center(
                    child: Text(
                      'Werkzeugpalette',
                      style: ErryText.klein.copyWith(color: c.text2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: ErrySpace.x3,
            top: ErrySpace.x3,
            child: ErryGlass(
              child: SizedBox(
                width: ErrySize.aufgabenPanel,
                height: 150,
                child: Center(
                  child: Text(
                    'Aufgaben-Panel',
                    style: ErryText.klein.copyWith(color: c.text2),
                  ),
                ),
              ),
            ),
          ),
        ],
        Positioned(
          left: ErrySpace.x3,
          top: ErrySpace.x3,
          child: _Anzeige(
            cache: cache,
            misst: _misst,
            glas: _glas,
            ergebnisse: _ergebnisse,
            onGlas: () => setState(() => _glas = !_glas),
            onMessen: () => _messen(beide: true),
          ),
        ),
      ],
    );
  }
}

class _Anzeige extends StatelessWidget {
  const _Anzeige({
    required this.cache,
    required this.misst,
    required this.glas,
    required this.ergebnisse,
    required this.onGlas,
    required this.onMessen,
  });

  final BildCache cache;
  final bool misst;
  final bool glas;
  final List<Ergebnis> ergebnisse;
  final VoidCallback onGlas;
  final VoidCallback onMessen;

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget knopf(String t, VoidCallback f) => GestureDetector(
      onTap: f,
      child: Container(
        margin: const EdgeInsets.only(right: ErrySpace.x2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.karte,
          borderRadius: BorderRadius.circular(ErryRadius.s),
          boxShadow: ErryShadow.aktivKarte,
        ),
        child: Text(t),
      ),
    );
    return SizedBox(
      width: 360,
      child: ErryGlass(
        opaque: true,
        child: Padding(
          padding: const EdgeInsets.all(ErrySpace.x3),
          child: ListenableBuilder(
            listenable: cache,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Stresstest', style: ErryText.zwischenueberschrift),
                const SizedBox(height: ErrySpace.x1),
                Text(
                  '1000 Elemente · 300 Fotos 4000 × 3000 · 80 Planseiten\n'
                  'Sichtbar: ${BoardMaler.zuletztSichtbar} · Bilder im '
                  'Speicher: ${cache.anzahl} '
                  '(${(cache.bytes / 1048576).round()} MB) · offen ${cache.offen}',
                  style: ErryText.klein.copyWith(color: c.text2),
                ),
                const SizedBox(height: ErrySpace.x2),
                if (misst)
                  const Text('Messung läuft – bitte nichts anfassen …')
                else
                  Row(
                    children: [
                      knopf('Messung starten', onMessen),
                      knopf(glas ? 'Glas aus' : 'Glas an', onGlas),
                    ],
                  ),
                for (final e in ergebnisse) ...[
                  const SizedBox(height: ErrySpace.x3),
                  Text(e.text, style: ErryText.klein),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
