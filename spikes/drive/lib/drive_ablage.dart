import 'dart:convert';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:sync/sync.dart';

/// Ablage des Sync-Kerns im Google Drive (KONZEPT.md, Abschnitt 9):
/// Ordner „Erry/sync“, darin pro Gerät fortlaufende Bündel-Dateien
/// `<gerät>_<nummer>.json`. Jedes Gerät schreibt nur seine eigenen Dateien.
class DriveAblage implements Ablage {
  DriveAblage(this.api);

  final drive.DriveApi api;
  String? _ordner;

  /// Für die Anzeige: wie viele Anfragen an Drive gingen.
  int anfragen = 0;

  static String dateiname(String geraet, int nummer) =>
      '${geraet}_${nummer.toString().padLeft(6, '0')}.json';

  Future<String> _syncOrdner() async {
    if (_ordner != null) return _ordner!;
    final erry = await _ordnerFinden('Erry', null);
    _ordner = await _ordnerFinden('sync', erry);
    return _ordner!;
  }

  Future<String> _ordnerFinden(String name, String? eltern) async {
    anfragen++;
    final q = StringBuffer(
      "name = '$name' and mimeType = 'application/vnd.google-apps.folder' "
      'and trashed = false',
    );
    if (eltern != null) q.write(" and '$eltern' in parents");
    final r = await api.files.list(q: q.toString(), $fields: 'files(id)');
    final da = r.files ?? [];
    if (da.isNotEmpty) return da.first.id!;
    anfragen++;
    final o = await api.files.create(
      drive.File(
        name: name,
        mimeType: 'application/vnd.google-apps.folder',
        parents: eltern == null ? null : [eltern],
      ),
    );
    return o.id!;
  }

  final Map<String, String> _ids = {};

  @override
  Future<void> buendelSchreiben(
    String geraet,
    int nummer,
    String inhalt,
  ) async {
    final ordner = await _syncOrdner();
    final bytes = utf8.encode(inhalt);
    anfragen++;
    final f = await api.files.create(
      drive.File(name: dateiname(geraet, nummer), parents: [ordner]),
      uploadMedia: drive.Media(
        Stream.value(bytes),
        bytes.length,
        contentType: 'application/json',
      ),
    );
    _ids[dateiname(geraet, nummer)] = f.id!;
  }

  @override
  Future<Map<String, int>> buendelAnzahl() async {
    final ordner = await _syncOrdner();
    final anzahl = <String, int>{};
    String? seite;
    do {
      anfragen++;
      final r = await api.files.list(
        q: "'$ordner' in parents and trashed = false",
        pageSize: 1000,
        pageToken: seite,
        $fields: 'nextPageToken, files(id,name)',
      );
      for (final f in r.files ?? <drive.File>[]) {
        final m = RegExp(r'^(.+)_(\d{6})\.json$').firstMatch(f.name ?? '');
        if (m == null) continue;
        _ids[f.name!] = f.id!;
        final n = int.parse(m.group(2)!) + 1;
        if (n > (anzahl[m.group(1)!] ?? 0)) anzahl[m.group(1)!] = n;
      }
      seite = r.nextPageToken;
    } while (seite != null);
    return anzahl;
  }

  @override
  Future<String> buendelLesen(String geraet, int nummer) async {
    final id = _ids[dateiname(geraet, nummer)];
    if (id == null) throw StateError('Bündel fehlt: $geraet $nummer');
    anfragen++;
    final media = await api.files.get(
      id,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    return utf8.decodeStream(media.stream);
  }
}
