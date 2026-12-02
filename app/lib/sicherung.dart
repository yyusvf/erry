import 'dart:io';

import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:path_provider/path_provider.dart';

/// Tägliche Sicherung (PHASE-1.md, Schritt 10): einmal am Tag eine Datei
/// `erry-sicherung-JJJJ-MM-TT.json` auf dem Gerät und – wenn verbunden – im
/// Drive-Ordner `Erry/Sicherungen`.
class Sicherung {
  Sicherung(this._daten, {Future<Directory> Function()? ordner})
    : _ordner = ordner ?? standardOrdner;

  final ErryDaten _daten;
  final Future<Directory> Function() _ordner;
  bool _laeuft = false;

  /// So viele Sicherungen bleiben auf dem Gerät und im Drive liegen.
  static const behalten = 30;

  static String _tag(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String dateiname(DateTime d) => 'erry-sicherung-${_tag(d)}.json';

  /// Ordner mit den Sicherungen auf diesem Gerät.
  static Future<Directory> standardOrdner() async {
    final basis = await getApplicationSupportDirectory();
    return Directory('${basis.path}/Sicherungen')..createSync(recursive: true);
  }

  /// Sichert, falls heute noch nicht geschehen. Lokal immer, ins Drive nur
  /// mit [ablage]. Fehler stören die App nicht; es wird später erneut
  /// versucht.
  Future<void> beiBedarf({DriveAblage? ablage}) async {
    if (_laeuft) return;
    _laeuft = true;
    try {
      final heute = _tag(DateTime.now());
      final lokal = await _daten.lokalLesen('sicherung.lokal') == heute;
      final drive = await _daten.lokalLesen('sicherung.drive') == heute;
      if (lokal && (drive || ablage == null)) return;
      final name = dateiname(DateTime.now());
      final inhalt = await _daten.sicherung();
      if (!lokal) {
        final o = await _ordner();
        File('${o.path}/$name').writeAsStringSync(inhalt);
        _alteLokalEntfernen(o);
        await _daten.lokalSchreiben('sicherung.lokal', heute);
      }
      if (!drive && ablage != null) {
        await ablage.sicherungSchreiben(name, inhalt, behalten: behalten);
        await _daten.lokalSchreiben('sicherung.drive', heute);
      }
    } on Object {
      // Nächster Versuch beim nächsten Abgleich.
    } finally {
      _laeuft = false;
    }
  }

  /// Sicherungen auf diesem Gerät, die neueste zuerst.
  Future<List<File>> liste() async {
    final o = await _ordner();
    return o
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  /// Sichert sofort (ersetzt die heutige Sicherung auf dem Gerät).
  Future<File> jetzt() async {
    final o = await _ordner();
    final f = File('${o.path}/${dateiname(DateTime.now())}')
      ..writeAsStringSync(await _daten.sicherung());
    _alteLokalEntfernen(o);
    await _daten.lokalSchreiben('sicherung.lokal', _tag(DateTime.now()));
    return f;
  }

  /// Spielt eine Sicherung ein (Fehlendes kommt zurück, Neueres bleibt).
  Future<int> einspielen(File f) =>
      _daten.sicherungEinspielen(f.readAsStringSync());

  /// Datum aus dem Dateinamen, z. B. 2026-12-02.
  static DateTime? datum(File f) {
    final m = RegExp(r'(\d{4})-(\d{2})-(\d{2})\.json$').firstMatch(f.path);
    if (m == null) return null;
    return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  /// Auf dem Gerät nur die neuesten [behalten] Sicherungen; ältere liegen
  /// zusätzlich im Drive (bzw. dessen Papierkorb).
  void _alteLokalEntfernen(Directory o) {
    final dateien =
        o
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    for (final f in dateien.skip(behalten)) {
      f.deleteSync();
    }
  }
}
