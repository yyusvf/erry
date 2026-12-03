import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:erry_data/erry_data.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import 'fehler.dart';

/// Ablage des Sync-Motors im eigenen Google Drive (KONZEPT.md, 9).
///
/// Aufbau: `<wurzel>/sync/` mit
/// - `<gerät>_<nummer>.json` – Bündel mit Änderungen
/// - `stand_<gerät>.json` – Gesamtstand des Geräts
///
/// Statt bei jedem Abgleich alles aufzulisten, fragt die Ablage Drive nur
/// nach Änderungen seit dem letzten Mal (Changes-API).
class DriveAblage implements Ablage, DateiFern {
  DriveAblage(this.api, {this.wurzel = 'Erry'});

  final drive.DriveApi api;

  /// Name des obersten Ordners. Tests nutzen einen eigenen Testordner.
  final String wurzel;

  String? _ordner;
  String? _seitenToken;

  /// Dateiname → Drive-ID, aktuell gehalten über die Changes-API.
  final Map<String, String> _index = {};

  /// Für die Anzeige: Anzahl der Anfragen an Drive.
  int anfragen = 0;

  static final _buendelName = RegExp(r'^(.+)_(\d{6})\.json$');
  static final _standName = RegExp(r'^stand_(.+)\.json$');

  static String buendelName(String geraet, int nummer) =>
      '${geraet}_${nummer.toString().padLeft(6, '0')}.json';
  static String standName(String geraet) => 'stand_$geraet.json';

  Future<T> _a<T>(Future<T> Function() f) {
    anfragen++;
    return driveAufruf(f);
  }

  // -------------------------------------------------------------------------
  // Ordner und Index
  // -------------------------------------------------------------------------

  Future<String> _syncOrdner() async {
    if (_ordner != null) return _ordner!;
    final oben = await _ordnerFinden(wurzel, null);
    _ordner = await _ordnerFinden('sync', oben);
    // Erstes Mal: vollständig auflisten und den Startpunkt für Änderungen
    // merken.
    final start = await _a(() => api.changes.getStartPageToken());
    _seitenToken = start.startPageToken;
    String? seite;
    do {
      final r = await _a(
        () => api.files.list(
          q: "'$_ordner' in parents and trashed = false",
          pageSize: 1000,
          pageToken: seite,
          $fields: 'nextPageToken, files(id,name)',
        ),
      );
      for (final f in r.files ?? <drive.File>[]) {
        _index[f.name!] = f.id!;
      }
      seite = r.nextPageToken;
    } while (seite != null);
    return _ordner!;
  }

  Future<String> _ordnerFinden(String name, String? eltern) async {
    final q = StringBuffer(
      "name = '$name' and mimeType = 'application/vnd.google-apps.folder' "
      'and trashed = false',
    );
    if (eltern != null) q.write(" and '$eltern' in parents");
    final r = await _a(
      () => api.files.list(q: q.toString(), $fields: 'files(id)'),
    );
    final da = r.files ?? [];
    if (da.isNotEmpty) return da.first.id!;
    final o = await _a(
      () => api.files.create(
        drive.File(
          name: name,
          mimeType: 'application/vnd.google-apps.folder',
          parents: eltern == null ? null : [eltern],
        ),
      ),
    );
    return o.id!;
  }

  /// Holt die Änderungen seit dem letzten Mal. Gibt `true` zurück, wenn sich
  /// im Sync-Ordner etwas getan hat.
  Future<bool> aktualisieren() async {
    final ordner = await _syncOrdner();
    var neu = false;
    var token = _seitenToken;
    while (token != null) {
      final t = token;
      final r = await _a(
        () => api.changes.list(
          t,
          pageSize: 1000,
          spaces: 'drive',
          $fields:
              'nextPageToken, newStartPageToken, '
              'changes(fileId, removed, file(name, parents, trashed))',
        ),
      );
      for (final c in r.changes ?? <drive.Change>[]) {
        final f = c.file;
        final weg = (c.removed ?? false) || (f?.trashed ?? false);
        if (weg) {
          _index.removeWhere((_, id) => id == c.fileId);
          neu = true;
        } else if (f != null && (f.parents ?? []).contains(ordner)) {
          _index[f.name!] = c.fileId!;
          neu = true;
        }
      }
      if (r.newStartPageToken != null) {
        _seitenToken = r.newStartPageToken;
        token = null;
      } else {
        token = r.nextPageToken;
      }
    }
    return neu;
  }

  // -------------------------------------------------------------------------
  // Ablage
  // -------------------------------------------------------------------------

  Future<String> _hochladen(String name, String inhalt, {String? id}) async {
    final ordner = await _syncOrdner();
    final bytes = utf8.encode(inhalt);
    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );
    final f = await _a(
      () => id == null
          ? api.files.create(
              drive.File(name: name, parents: [ordner]),
              uploadMedia: media,
            )
          : api.files.update(drive.File(), id, uploadMedia: media),
    );
    _index[name] = f.id!;
    return f.id!;
  }

  Future<String> _lesen(String id) async {
    final media = await _a(
      () => api.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia),
    );
    return utf8.decodeStream((media as drive.Media).stream);
  }

  @override
  Future<void> buendelSchreiben(String geraet, int nummer, String inhalt) =>
      _hochladen(buendelName(geraet, nummer), inhalt);

  @override
  Future<Map<String, int>> buendelAnzahl() async {
    await aktualisieren();
    final anzahl = <String, int>{};
    for (final name in _index.keys) {
      final m = _buendelName.firstMatch(name);
      if (m == null) continue;
      final n = int.parse(m.group(2)!) + 1;
      final g = m.group(1)!;
      if (n > (anzahl[g] ?? 0)) anzahl[g] = n;
    }
    return anzahl;
  }

  @override
  Future<String> buendelLesen(String geraet, int nummer) async {
    await _syncOrdner();
    final id = _index[buendelName(geraet, nummer)];
    if (id == null) throw StateError('Bündel fehlt: $geraet $nummer');
    return _lesen(id);
  }

  /// In den Drive-Papierkorb – nie endgültig gelöscht.
  @override
  Future<void> buendelEntfernen(String geraet, int nummer) async {
    await _syncOrdner();
    final name = buendelName(geraet, nummer);
    final id = _index[name];
    if (id == null) return;
    await _a(() => api.files.update(drive.File(trashed: true), id));
    _index.remove(name);
  }

  @override
  Future<void> standSchreiben(String geraet, String inhalt) async {
    await _syncOrdner();
    final name = standName(geraet);
    await _hochladen(name, inhalt, id: _index[name]);
  }

  @override
  Future<Map<String, String>> staendeLesen() async {
    await aktualisieren();
    final staende = <String, String>{};
    for (final e in _index.entries) {
      final m = _standName.firstMatch(e.key);
      if (m != null) staende[m.group(1)!] = await _lesen(e.value);
    }
    return staende;
  }

  // -------------------------------------------------------------------------
  // Sicherungen (PHASE-1.md, Schritt 10)
  // -------------------------------------------------------------------------

  /// Legt eine Sicherung in `<wurzel>/Sicherungen` ab (gleicher Name wird
  /// ersetzt) und legt alles außer den neuesten [behalten] in den
  /// Drive-Papierkorb – endgültig gelöscht wird nichts.
  Future<void> sicherungSchreiben(
    String name,
    String inhalt, {
    int behalten = 30,
  }) async {
    final oben = await _ordnerFinden(wurzel, null);
    final ordner = await _ordnerFinden('Sicherungen', oben);
    final da = await _a(
      () => api.files.list(
        q: "'$ordner' in parents and trashed = false",
        pageSize: 1000,
        orderBy: 'name desc',
        $fields: 'files(id,name)',
      ),
    );
    final dateien = da.files ?? <drive.File>[];
    final gleich = dateien.where((f) => f.name == name).firstOrNull;
    final bytes = utf8.encode(inhalt);
    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );
    await _a(
      () => gleich == null
          ? api.files.create(
              drive.File(name: name, parents: [ordner]),
              uploadMedia: media,
            )
          : api.files.update(drive.File(), gleich.id!, uploadMedia: media),
    );
    final alle = [
      name,
      for (final f in dateien)
        if (f.name != name) f.name!,
    ]..sort((x, y) => y.compareTo(x));
    final alt = alle.skip(behalten).toSet();
    for (final f in dateien) {
      if (alt.contains(f.name)) {
        await _a(() => api.files.update(drive.File(trashed: true), f.id!));
      }
    }
  }

  // -------------------------------------------------------------------------
  // Dateien (Bilder, PDFs) in `<wurzel>/dateien`, als normale Dateien
  // -------------------------------------------------------------------------

  String? _dateiOrdner;

  /// Dateiname → Drive-ID im Dateien-Ordner.
  final Map<String, String> _dateiIds = {};

  Future<String> _dateienOrdner() async {
    if (_dateiOrdner != null) return _dateiOrdner!;
    final oben = await _ordnerFinden(wurzel, null);
    return _dateiOrdner = await _ordnerFinden('dateien', oben);
  }

  @override
  Future<Set<String>> dateienListe() async {
    final ordner = await _dateienOrdner();
    String? seite;
    do {
      final r = await _a(
        () => api.files.list(
          q: "'$ordner' in parents and trashed = false",
          pageSize: 1000,
          pageToken: seite,
          $fields: 'nextPageToken, files(id,name)',
        ),
      );
      for (final f in r.files ?? <drive.File>[]) {
        _dateiIds[f.name!] = f.id!;
      }
      seite = r.nextPageToken;
    } while (seite != null);
    return _dateiIds.keys.toSet();
  }

  @override
  Future<void> dateiSchreiben(String name, Uint8List inhalt) async {
    final ordner = await _dateienOrdner();
    final f = await _a(
      () => api.files.create(
        drive.File(name: name, parents: [ordner]),
        uploadMedia: drive.Media(
          Stream.value(inhalt),
          inhalt.length,
          contentType: _mimeTyp(name),
        ),
        $fields: 'id',
      ),
    );
    _dateiIds[name] = f.id!;
  }

  @override
  Future<Uint8List> dateiLesen(String name) async {
    var id = _dateiIds[name];
    if (id == null) {
      final ordner = await _dateienOrdner();
      final r = await _a(
        () => api.files.list(
          q: "name = '$name' and '$ordner' in parents and trashed = false",
          $fields: 'files(id)',
        ),
      );
      id = r.files?.firstOrNull?.id;
      if (id == null) throw StateError('Datei fehlt im Drive: $name');
      _dateiIds[name] = id;
    }
    final fertigeId = id;
    final media = await _a(
      () => api.files.get(
        fertigeId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ),
    ) as drive.Media;
    final teile = BytesBuilder(copy: false);
    await media.stream.forEach(teile.add);
    return teile.takeBytes();
  }

  static String _mimeTyp(String name) =>
      switch (name.substring(name.lastIndexOf('.') + 1)) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'gif' => 'image/gif',
        'webp' => 'image/webp',
        'heic' => 'image/heic',
        'tif' || 'tiff' => 'image/tiff',
        'pdf' => 'application/pdf',
        _ => 'application/octet-stream',
      };

  /// Nur für Tests: den ganzen Testordner in den Papierkorb legen.
  Future<void> wurzelInPapierkorb() async {
    final r = await _a(
      () => api.files.list(
        q:
            "name = '$wurzel' and mimeType = "
            "'application/vnd.google-apps.folder' and trashed = false",
        $fields: 'files(id)',
      ),
    );
    for (final f in r.files ?? <drive.File>[]) {
      await _a(() => api.files.update(drive.File(trashed: true), f.id!));
    }
  }
}
