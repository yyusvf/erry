import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path_provider/path_provider.dart';
import 'package:sync/sync.dart';

import 'drive_ablage.dart';

/// Alltagstest für Schritt 6: eine Aufgabenliste, die über das eigene
/// Google Drive zwischen Mac, PC und iPhone synchronisiert.
class SyncTestAnsicht extends StatefulWidget {
  const SyncTestAnsicht({required this.api, super.key});

  final drive.DriveApi api;

  @override
  State<SyncTestAnsicht> createState() => _SyncTestAnsichtState();
}

class _SyncTestAnsichtState extends State<SyncTestAnsicht> {
  Geraet? _geraet;
  DriveAblage? _ablage;
  Timer? _timer;
  String _status = 'Starte Sync …';
  bool _fehler = false;
  DateTime? _zuletzt;
  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    _starten();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Fester Gerätename, über Neustarts hinweg gleich.
  Future<String> _geraetName() async {
    final o = await getApplicationSupportDirectory();
    final f = File('${o.path}/geraet.txt');
    if (f.existsSync()) return f.readAsStringSync().trim();
    final zufall = math.Random().nextInt(0xFFFF).toRadixString(16);
    final name = '${Platform.operatingSystem}-$zufall';
    await f.writeAsString(name);
    return name;
  }

  Future<void> _starten() async {
    final ablage = DriveAblage(widget.api);
    final g = Geraet(await _geraetName(), ablage);
    _ablage = ablage;
    try {
      final sw = Stopwatch()..start();
      await g.starten();
      _melden('Gestartet in ${sw.elapsedMilliseconds} ms.');
    } catch (e) {
      _melden('Start ohne Verbindung: $e', fehler: true);
    }
    setState(() => _geraet = g);
    // Alle 15 Sekunden abgleichen, solange die Ansicht offen ist.
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _abgleichen());
  }

  void _melden(String t, {bool fehler = false}) => setState(() {
    _status = t;
    _fehler = fehler;
    if (!fehler) _zuletzt = DateTime.now();
  });

  Future<void> _abgleichen() async {
    final g = _geraet;
    if (g == null || _laeuft) return;
    setState(() => _laeuft = true);
    try {
      final sw = Stopwatch()..start();
      await g.hochladen();
      final neu = await g.abholen();
      _melden(
        'Abgeglichen in ${sw.elapsedMilliseconds} ms, $neu neue Änderungen.',
      );
    } catch (e) {
      // Offline: Änderungen bleiben im Ausgang und gehen beim nächsten Mal mit.
      _melden('Keine Verbindung – Änderungen warten lokal.', fehler: true);
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  void _neu() {
    final g = _geraet!;
    final id = '${DateTime.now().millisecondsSinceEpoch}-${g.name}';
    final z = DateTime.now();
    g.setzen(
      'aufgabe',
      id,
      'titel',
      'Aufgabe von ${g.name} um ${z.hour}:${z.minute.toString().padLeft(2, '0')}'
          ':${z.second.toString().padLeft(2, '0')}',
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    final g = _geraet;
    final ids = g == null
        ? <String>[]
        : [
            for (final id in g.ids('aufgabe'))
              if (g.lesen('aufgabe', id, feldGeloescht) != true) id,
          ];
    Widget knopf(String t, VoidCallback f) => GestureDetector(
      onTap: f,
      child: Container(
        margin: const EdgeInsets.only(right: ErrySpace.x2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: c.karte,
          borderRadius: BorderRadius.circular(ErryRadius.s),
          boxShadow: ErryShadow.aktivKarte,
        ),
        child: Text(t),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sync-Test', style: ErryText.seitentitel),
        const SizedBox(height: ErrySpace.x1),
        Text(
          'Gerät: ${g?.name ?? '…'} · '
          '${_zuletzt == null ? 'noch nie abgeglichen' : 'zuletzt ${_zuletzt!.hour}:${_zuletzt!.minute.toString().padLeft(2, '0')}:${_zuletzt!.second.toString().padLeft(2, '0')}'}'
          ' · ${_ablage?.anfragen ?? 0} Drive-Anfragen',
          style: ErryText.klein.copyWith(color: c.text3),
        ),
        const SizedBox(height: ErrySpace.x1),
        Text(
          _status,
          style: ErryText.oberflaeche.copyWith(
            color: _fehler ? c.ueberfaellig : c.text2,
          ),
        ),
        const SizedBox(height: ErrySpace.x3),
        if (g != null)
          Row(
            children: [
              knopf('Aufgabe hinzufügen', _neu),
              knopf(_laeuft ? 'gleicht ab …' : 'Jetzt abgleichen', _abgleichen),
            ],
          ),
        const SizedBox(height: ErrySpace.x3),
        for (final id in ids)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final erledigt = g.lesen('aufgabe', id, 'erledigt') == true;
              g.setzen('aufgabe', id, 'erledigt', !erledigt);
              setState(() {});
            },
            onLongPress: () {
              g.loeschen('aufgabe', id);
              setState(() {});
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text(
                    g!.lesen('aufgabe', id, 'erledigt') == true ? '☑' : '☐',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: ErrySpace.x2),
                  Text('${g.lesen('aufgabe', id, 'titel')}'),
                ],
              ),
            ),
          ),
        if (g != null)
          Padding(
            padding: const EdgeInsets.only(top: ErrySpace.x2),
            child: Text(
              'Antippen = erledigt umschalten · lange drücken = in den Papierkorb',
              style: ErryText.klein.copyWith(color: c.text3),
            ),
          ),
      ],
    );
  }
}
