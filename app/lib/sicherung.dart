import 'dart:io';

import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:path_provider/path_provider.dart';

/// Tägliche Sicherung (PHASE-1.md, Schritt 10): einmal am Tag eine Datei
/// `erry-sicherung-JJJJ-MM-TT.json` auf dem Gerät und – wenn verbunden – im
/// Drive-Ordner `Erry/Sicherungen`.
class Sicherung {
  Sicherung(this._daten);

  final ErryDaten _daten;
  bool _laeuft = false;

  /// So viele Sicherungen bleiben auf dem Gerät und im Drive liegen.
  static const behalten = 30;

  static String _tag(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String dateiname(DateTime d) => 'erry-sicherung-${_tag(d)}.json';

  /// Ordner mit den Sicherungen auf diesem Gerät.
  static Future<Directory> ordner() async {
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
        final o = await ordner();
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
