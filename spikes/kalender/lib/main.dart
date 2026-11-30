import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sync/sync.dart';

import 'logik.dart';

/// Phase 0, Schritt 7: Apple Kalender lesen und für Windows spiegeln.
/// Wird nicht in die eigentliche App übernommen.
void main() => runApp(const KalenderApp());

const _kanal = MethodChannel('erry/kalender');

/// Beispiel-Regeln, wie sie später pro Projekt eingestellt werden.
const _regeln = [
  Regel('Entwerfen 3', stichworte: ['Entwerfen', 'Korrektur', 'Abgabe']),
  Regel('Baukonstruktion', stichworte: ['Baukon']),
  Regel('Gym', stichworte: ['Gym', 'Training']),
];

class KalenderApp extends StatelessWidget {
  const KalenderApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Erry Kalender',
    color: ErryColors.light.text1,
    debugShowCheckedModeBanner: false,
    builder: (context, _) => ErryThemeScope(
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: ErryText.oberflaeche.copyWith(
            color: ErryTheme.of(context).text1,
          ),
          child: const KalenderSeite(),
        ),
      ),
    ),
  );
}

class KalenderSeite extends StatefulWidget {
  const KalenderSeite({super.key});

  @override
  State<KalenderSeite> createState() => _KalenderSeiteState();
}

class _KalenderSeiteState extends State<KalenderSeite> {
  String _status = 'Prüfe Zugriff …';
  List<Termin> _termine = [];
  Map<String, String> _projekte = {};
  int _beiWindows = 0;
  int _ms = 0;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    var status = await _kanal.invokeMethod<String>('status');
    if (status == 'offen') {
      final ok = await _kanal.invokeMethod<bool>('zugriff') ?? false;
      status = ok ? 'voll' : 'verweigert';
    }
    if (status != 'voll') {
      setState(
        () => _status =
            'Kein Zugriff auf den Kalender. Bitte in den Systemeinstellungen '
            'unter Datenschutz → Kalender erlauben.',
      );
      return;
    }
    final sw = Stopwatch()..start();
    final roh = await _kanal.invokeListMethod<Map<Object?, Object?>>(
      'termine',
      56,
    );
    final termine = [
      for (final m in roh ?? const <Map<Object?, Object?>>[])
        Termin.ausKanal(m),
    ]..sort((a, b) => a.start.compareTo(b.start));
    sw.stop();

    // Spiegelung durchspielen: Mac schreibt, „Windows“ liest über die Ablage.
    final ablage = SpeicherAblage();
    final mac = Geraet('mac', ablage);
    final windows = Geraet('windows', ablage);
    spiegeln(mac, termine, {});
    await mac.abgleichen();
    await windows.abgleichen();
    final beiWindows = termine
        .where((t) => windows.lesen('termin', t.id, 'titel') == t.titel)
        .length;

    setState(() {
      _termine = termine;
      _projekte = zuordnen(termine, _regeln);
      _beiWindows = beiWindows;
      _ms = sw.elapsedMilliseconds;
      _status = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final kalender = _termine.map((t) => t.kalender).toSet();
    return ColoredBox(
      color: c.flaeche,
      child: ListView(
        padding: const EdgeInsets.all(ErrySpace.x8),
        children: [
          Text('Apple Kalender', style: ErryText.projekttitel),
          const SizedBox(height: ErrySpace.x2),
          if (_status.isNotEmpty)
            Text(_status, style: ErryText.fliesstext.copyWith(color: c.text2))
          else ...[
            Text(
              '${_termine.length} Termine in den nächsten 8 Wochen · '
              '${kalender.length} Kalender · gelesen in $_ms ms\n'
              'Projekten zugeordnet: ${_projekte.length} · '
              'per Sync bei Windows angekommen: $_beiWindows von '
              '${_termine.length}',
              style: ErryText.oberflaeche.copyWith(color: c.text2),
            ),
            const SizedBox(height: ErrySpace.x6),
            for (final t in _termine.take(40)) _zeile(c, t),
          ],
        ],
      ),
    );
  }

  Widget _zeile(ErryColors c, Termin t) {
    String zwei(int n) => n.toString().padLeft(2, '0');
    final tag = '${zwei(t.start.day)}.${zwei(t.start.month)}.';
    final zeit = t.ganztaegig
        ? 'ganztägig'
        : '${zwei(t.start.hour)}:${zwei(t.start.minute)}';
    final projekt = _projekte[t.id];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$tag $zeit',
              style: ErryText.oberflaeche.copyWith(color: c.text3),
            ),
          ),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: Color(int.parse('FF${t.farbe.substring(1)}', radix: 16)),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: ErrySpace.x2),
          Expanded(
            child: Text(t.titel, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Text(
            projekt ?? t.kalender,
            style: ErryText.klein.copyWith(
              color: projekt != null ? c.text1 : c.text3,
            ),
          ),
        ],
      ),
    );
  }
}
