import 'dart:io';

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Datei-Karten (PHASE-3.md, Schritt 1): Vorschaubilder und Öffnen im
/// Standardprogramm.
///
/// Vorschauen kommen am Mac und iPhone von Quick Look und werden im
/// App-Ordner unter `vorschauen` aufgehoben (sie lassen sich jederzeit neu
/// erzeugen, darum nicht im Drive). Auf Windows gibt es keine: dort zeigt
/// die Karte das Formatkürzel.
class DateiDienst {
  DateiDienst(this.daten);

  final ErryDaten daten;

  static const _kanal = MethodChannel('erry/bilder');

  /// Kantenlänge der Vorschaubilder in Pixeln.
  static const vorschauPixel = 512;

  static bool get _quickLook =>
      !Platform.environment.containsKey('FLUTTER_TEST') &&
      (Platform.isMacOS || Platform.isIOS);

  Future<Directory> _ordner(String name) async =>
      Directory('${(await getApplicationSupportDirectory()).path}/$name');

  /// Für [BildSpeicher.laden]: PNG-Vorschau der Datei [datei], sonst null.
  Future<Uint8List?> vorschau(String datei) async {
    if (!_quickLook || !Dateien.gueltig(datei)) return null;
    try {
      final ziel = File('${(await _ordner('vorschauen')).path}/$datei.png');
      if (ziel.existsSync()) return await ziel.readAsBytes();
      final quelle = await daten.dateiLokal(datei);
      if (quelle == null) return null;
      final png = await _kanal.invokeMethod<Uint8List>('vorschau', {
        'pfad': quelle.path,
        'groesse': vorschauPixel.toDouble(),
      });
      if (png == null) return null;
      await ziel.parent.create(recursive: true);
      await ziel.writeAsBytes(png);
      return png;
    } on Object {
      return null;
    }
  }

  /// Öffnet die Datei von [e] im Standardprogramm. Geöffnet wird eine
  /// schreibgeschützte Kopie mit dem ursprünglichen Namen: Änderungen dort
  /// gingen sonst still verloren, weil Erry die Datei nach Inhalt ablegt.
  /// Gibt zurück, ob es geklappt hat.
  /// Verknüpfte Drive-Dateien öffnen dagegen das Original ([driveOeffnen]).
  Future<bool> oeffnen(BoardElement e) {
    if (ElementStil.verknuepft(e)) return driveOeffnen(e);
    final datei = e.datei;
    if (datei == null) return Future.value(false);
    return dateiOeffnen(datei, anzeigeName(e));
  }

  /// Schreibgeschützte Kopie der abgelegten Datei [datei] unter ihrem
  /// Namen [name] (zum Öffnen und für Quick Look); null, wenn sie fehlt.
  Future<File?> kopieZumAnsehen(String datei, String name) async {
    try {
      final quelle = await daten.dateiLokal(datei);
      if (quelle == null) return null;
      final ordner = Directory(
        '${(await _ordner('geoeffnet')).path}/${datei.split('.').first}',
      );
      final ziel = File('${ordner.path}/${nameMitEndung(name, datei)}');
      if (!ziel.existsSync()) {
        await ordner.create(recursive: true);
        await quelle.copy(ziel.path);
        if (!Platform.isWindows) {
          await Process.run('chmod', ['444', ziel.path]);
        }
      }
      return ziel;
    } on Object {
      return null;
    }
  }

  /// Wie [oeffnen], für eine abgelegte Datei mit dem Namen [name].
  Future<bool> dateiOeffnen(String datei, String name) async {
    try {
      final ziel = await kopieZumAnsehen(datei, name);
      if (ziel == null) return false;
      if (Platform.isWindows) {
        final r = await Process.run('explorer.exe', [ziel.path]);
        // explorer.exe meldet auch bei Erfolg oft 1.
        return r.exitCode <= 1;
      }
      return await _kanal.invokeMethod<bool>('oeffnen', ziel.path) ?? false;
    } on Object {
      return false;
    }
  }

  /// Ob es die Übersicht von macOS (Quick Look) gibt.
  static bool get hatQuickLook => _quickLook && Platform.isMacOS;

  /// Zeigt die Datei in der Übersicht von macOS; ein zweites Mal schließt
  /// sie (Leertaste, Feedback-Runde 1).
  Future<bool> quickLook(String datei, String name) async {
    if (!hatQuickLook) return false;
    final ziel = await kopieZumAnsehen(datei, name);
    if (ziel == null) return false;
    try {
      return await _kanal.invokeMethod<bool>('quickLook', [ziel.path]) ?? false;
    } on Object {
      return false;
    }
  }

  /// Große Quick-Look-Vorschau (PNG) für die Vorschau in Erry; nicht
  /// gespeichert.
  Future<Uint8List?> vorschauGross(
    String datei, {
    double groesse = 1600,
  }) async {
    if (!_quickLook || !Dateien.gueltig(datei)) return null;
    try {
      final quelle = await daten.dateiLokal(datei);
      if (quelle == null) return null;
      return await _kanal.invokeMethod<Uint8List>('vorschau', {
        'pfad': quelle.path,
        'groesse': groesse,
      });
    } on Object {
      return null;
    }
  }

  /// Öffnet einen Web-Link im Standardbrowser (Link-Karten, PHASE-3.md,
  /// Schritt 2). Nur http und https.
  Future<bool> linkOeffnen(Uri link) async {
    if (!(link.isScheme('http') || link.isScheme('https'))) return false;
    try {
      if (Platform.isWindows) {
        final r = await Process.run('rundll32', [
          'url.dll,FileProtocolHandler',
          link.toString(),
        ]);
        return r.exitCode == 0;
      }
      return await _kanal.invokeMethod<bool>('link', link.toString()) ?? false;
    } on Object {
      return false;
    }
  }

  /// Öffnet eine verknüpfte Drive-Datei (PHASE-3.md, Schritt 5): mit
  /// Google Drive für Desktop die echte Datei, sonst im Browser. Nie eine
  /// heruntergeladene Kopie, sonst kämen Änderungen nicht im Drive an.
  Future<bool> driveOeffnen(BoardElement e) async {
    final pfad = e.stil[ElementStil.drivePfad] as String?;
    if (pfad != null && !pfad.contains('..')) {
      try {
        if (Platform.isWindows) {
          // Drive für Desktop hängt sich als eigenes Laufwerk ein.
          for (final l in 'GHIJKLMNOPQRSTUVWXYZDEF'.split('')) {
            for (final ablage in ['Meine Ablage', 'My Drive']) {
              final f = File('$l:\\$ablage\\${pfad.replaceAll('/', '\\')}');
              if (f.existsSync()) {
                final r = await Process.run('explorer.exe', [f.path]);
                return r.exitCode <= 1;
              }
            }
          }
        } else if (await _kanal.invokeMethod<bool>('driveOeffnen', pfad) ??
            false) {
          return true;
        }
      } on Object {
        // Weiter mit dem Browser.
      }
    }
    final link = Uri.tryParse(e.stil[ElementStil.driveLink] as String? ?? '');
    if (link == null) return false;
    return linkOeffnen(link);
  }

  /// Dateiname zum Öffnen: der gespeicherte Name ohne Pfadzeichen, mit der
  /// Endung der abgelegten Datei.
  static String anzeigeName(BoardElement e) =>
      nameMitEndung(e.inhalt, e.datei ?? '');

  /// [name] ohne Pfadzeichen, mit der Endung der abgelegten Datei [datei].
  static String nameMitEndung(String name, String datei) {
    final punkt = datei.lastIndexOf('.');
    final endung = punkt < 0 ? '' : datei.substring(punkt + 1);
    var n = name.replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1f]'), '_').trim();
    if (n.isEmpty) n = 'Datei';
    if (endung.isNotEmpty && !n.toLowerCase().endsWith('.$endung')) {
      n = '$n.$endung';
    }
    return n;
  }
}
