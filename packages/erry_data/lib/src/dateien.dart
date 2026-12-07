import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Gegenstelle für Dateien im eigenen Google Drive (`Erry/dateien`), siehe
/// erry_drive. Dort liegen sie als normale Dateien.
abstract class DateiFern {
  /// Namen aller Dateien in der Ablage.
  Future<Set<String>> dateienListe();
  Future<void> dateiSchreiben(String name, Uint8List inhalt);
  Future<Uint8List> dateiLesen(String name);
}

/// Datei-Gegenstelle im Arbeitsspeicher, für Tests.
class SpeicherDateiFern implements DateiFern {
  final Map<String, Uint8List> dateien = {};
  int gelesen = 0;
  int geschrieben = 0;

  @override
  Future<Set<String>> dateienListe() async => dateien.keys.toSet();

  @override
  Future<void> dateiSchreiben(String name, Uint8List inhalt) async {
    geschrieben++;
    dateien[name] = inhalt;
  }

  @override
  Future<Uint8List> dateiLesen(String name) async {
    gelesen++;
    final d = dateien[name];
    if (d == null) throw StateError('Datei fehlt: $name');
    return d;
  }
}

/// Dateien nach Inhalt (KONZEPT.md, 9): Der Name ist die SHA-256-Prüfsumme
/// des Inhalts plus Endung. Gleiche Dateien liegen dadurch nur einmal im
/// Speicher, und zwei Geräte können nie verschiedene Inhalte unter einem
/// Namen ablegen. Gelöscht wird hier nie etwas.
///
/// Lokal liegen sie in [ordner] unter `<ersten zwei Zeichen>/<name>`.
class Dateien {
  Dateien(this.ordner);

  final Directory ordner;

  /// Gegenstelle im Drive; null ohne Anmeldung oder im Beispiel-Modus.
  DateiFern? fern;

  /// Namen, die im Drive schon liegen (einmal pro Sitzung aufgelistet).
  Set<String>? _fernBekannt;
  final _laufend = <String, Future<Uint8List?>>{};

  /// Zuletzt vergeblich geholt: nicht bei jedem Bild neu versuchen.
  final _fehlt = <String, DateTime>{};
  static const _erneutVersuchen = Duration(minutes: 1);

  static final _muster = RegExp(r'^[0-9a-f]{64}\.[a-z0-9]{1,5}$');

  /// Ist [name] ein gültiger Dateiname der Ablage?
  static bool gueltig(String name) => _muster.hasMatch(name);

  static Future<String> _pruefsumme(Uint8List inhalt) =>
      Isolate.run(() => sha256.convert(inhalt).toString());

  File _datei(String name) =>
      File('${ordner.path}/${name.substring(0, 2)}/$name');

  /// Legt [inhalt] ab und gibt den Namen zurück. Liegt die Datei schon da,
  /// wird nichts geschrieben.
  Future<String> ablegen(Uint8List inhalt, String endung) async {
    var e = endung.toLowerCase().replaceAll('.', '');
    if (!RegExp(r'^[a-z0-9]{1,5}$').hasMatch(e)) e = 'bin';
    final name = '${await _pruefsumme(inhalt)}.$e';
    await _schreiben(name, inhalt);
    return name;
  }

  Future<void> _schreiben(String name, Uint8List inhalt) async {
    final f = _datei(name);
    if (f.existsSync()) return;
    await f.parent.create(recursive: true);
    // Erst vollständig schreiben, dann umbenennen: nie halbe Dateien.
    final teil = File('${f.path}.teil');
    await teil.writeAsBytes(inhalt, flush: true);
    await teil.rename(f.path);
  }

  bool vorhanden(String name) => gueltig(name) && _datei(name).existsSync();

  /// Die Datei auf diesem Gerät (vorher aus dem Drive geholt, falls sie
  /// fehlt); null, wenn sie nirgends zu bekommen ist. Nur lesen, nie
  /// verändern: der Name ist die Prüfsumme des Inhalts.
  Future<File?> lokal(String name) async {
    if (!gueltig(name)) return null;
    final f = _datei(name);
    if (f.existsSync()) return f;
    final inhalt = await lesen(name);
    if (inhalt == null) return null;
    await _schreiben(name, inhalt);
    return f;
  }

  /// Inhalt von [name]; fehlt die Datei auf diesem Gerät, wird sie aus dem
  /// Drive geholt (auf dem iPhone so nur bei Bedarf). Null, wenn sie
  /// nirgends zu bekommen ist.
  Future<Uint8List?> lesen(String name) {
    if (!gueltig(name)) return Future.value();
    final f = _datei(name);
    if (f.existsSync()) return f.readAsBytes();
    // Den Eintrag ohne Rückgabewert entfernen: whenComplete würde sonst auf
    // das entfernte Future warten, also auf sich selbst.
    return _laufend[name] ??= _holen(name).whenComplete(() {
      _laufend.remove(name);
    });
  }

  Future<Uint8List?> _holen(String name) async {
    final r = fern;
    if (r == null) return null;
    final zuletzt = _fehlt[name];
    if (zuletzt != null &&
        DateTime.now().difference(zuletzt) < _erneutVersuchen) {
      return null;
    }
    try {
      final inhalt = await r.dateiLesen(name);
      // Nur übernehmen, was wirklich zur Prüfsumme passt.
      if (!name.startsWith(await _pruefsumme(inhalt))) {
        _fehlt[name] = DateTime.now();
        return null;
      }
      await _schreiben(name, inhalt);
      _fernBekannt?.add(name);
      _fehlt.remove(name);
      return inhalt;
    } on Object {
      _fehlt[name] = DateTime.now();
      return null;
    }
  }

  /// Namen aller Dateien auf diesem Gerät.
  List<String> lokaleNamen() {
    if (!ordner.existsSync()) return const [];
    return [
      for (final e in ordner.listSync(recursive: true))
        if (e is File && gueltig(e.uri.pathSegments.last))
          e.uri.pathSegments.last,
    ];
  }

  /// Lädt Dateien hoch, die im Drive noch fehlen (höchstens [hoechstens]
  /// pro Durchgang). Gibt zurück, wie viele es waren. Fehler der
  /// Gegenstelle gehen an den Aufrufer (Sync-Anzeige).
  Future<int> hochladen({int hoechstens = 10}) async {
    final r = fern;
    if (r == null) return 0;
    final da = _fernBekannt ??= await r.dateienListe();
    var n = 0;
    for (final name in lokaleNamen()) {
      if (da.contains(name)) continue;
      await r.dateiSchreiben(name, await _datei(name).readAsBytes());
      da.add(name);
      if (++n >= hoechstens) break;
    }
    return n;
  }

  /// Holt fehlende Dateien vorab (Mac und Windows; das iPhone holt nur bei
  /// Bedarf). Gibt zurück, wie viele es waren.
  Future<int> vorabHolen(Iterable<String> namen, {int hoechstens = 5}) async {
    if (fern == null) return 0;
    var n = 0;
    for (final name in namen) {
      if (!gueltig(name) || vorhanden(name)) continue;
      if (await lesen(name) != null) n++;
      if (n >= hoechstens) break;
    }
    return n;
  }

  /// Nach dem Verbinden mit einem anderen Konto neu auflisten.
  void fernVergessen() {
    _fernBekannt = null;
    _fehlt.clear();
  }
}
