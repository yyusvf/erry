import 'dart:async';
import 'dart:typed_data';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import 'fehler.dart';

/// Eine Datei oder ein Ordner im eigenen Google Drive (Drive-Browser,
/// PHASE-3.md, Schritt 5).
class DriveEintrag {
  const DriveEintrag({
    required this.id,
    required this.name,
    required this.mime,
    this.bytes,
    this.geaendert,
    this.version,
    this.vorschau,
    this.link,
    this.eltern,
  });

  factory DriveEintrag.aus(drive.File f) => DriveEintrag(
    id: f.id!,
    name: f.name ?? '',
    mime: f.mimeType ?? '',
    bytes: int.tryParse(f.size ?? ''),
    geaendert: f.modifiedTime?.toLocal(),
    version: f.version,
    vorschau: f.thumbnailLink,
    link: f.webViewLink,
    eltern: f.parents?.firstOrNull,
  );

  final String id;
  final String name;
  final String mime;
  final int? bytes;
  final DateTime? geaendert;

  /// Zählt bei jeder Änderung hoch (auch bei Google-Dokumenten).
  final String? version;

  /// Vorschaubild von Google (nur mit Anmeldung abrufbar).
  final String? vorschau;

  /// Adresse zum Öffnen im Browser.
  final String? link;
  final String? eltern;

  static const ordnerMime = 'application/vnd.google-apps.folder';

  bool get istOrdner => mime == ordnerMime;

  /// Google-Dokument, -Tabelle, -Präsentation …: keine Datei im eigentlichen
  /// Sinn, Erry holt davon ein PDF.
  bool get istGoogleDokument =>
      mime.startsWith('application/vnd.google-apps.') && !istOrdner;

  /// Name, unter dem Erry die Datei ablegt (Google-Dokumente als PDF).
  String get dateiname => istGoogleDokument ? '$name.pdf' : name;
}

/// Liest im eigenen Drive: Ordner, zuletzt geänderte Dateien, Suche,
/// Inhalte. Braucht nur Leserechte (`drive.readonly`).
class DriveBrowser {
  DriveBrowser(this.api, this.client);

  final drive.DriveApi api;

  /// Angemeldeter Zugang, für die Vorschaubilder von Google.
  final http.Client client;

  static const _felder =
      'id,name,mimeType,size,modifiedTime,version,thumbnailLink,'
      'webViewLink,parents';

  Future<List<DriveEintrag>> _liste(String q, {String? sortierung}) async {
    final r = await driveAufruf(
      () => api.files.list(
        q: '$q and trashed = false',
        orderBy: sortierung ?? 'folder,modifiedTime desc',
        pageSize: 200,
        spaces: 'drive',
        $fields: 'files($_felder)',
      ),
    );
    return [for (final f in r.files ?? <drive.File>[]) DriveEintrag.aus(f)];
  }

  /// Inhalt eines Ordners ([id] null: „Meine Ablage“), Ordner zuerst,
  /// sonst zuletzt geänderte zuerst.
  Future<List<DriveEintrag>> ordner(String? id) =>
      _liste("'${id ?? 'root'}' in parents");

  /// Zuletzt geänderte Dateien (ohne Ordner).
  Future<List<DriveEintrag>> zuletzt() => _liste(
    "mimeType != '${DriveEintrag.ordnerMime}'",
    sortierung: 'modifiedTime desc',
  );

  /// Dateien und Ordner, deren Name [text] enthält.
  Future<List<DriveEintrag>> suchen(String text) {
    final t = text.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
    return _liste("name contains '$t'", sortierung: 'modifiedTime desc');
  }

  /// Aktueller Stand einer Datei; null, wenn sie gelöscht oder nicht mehr
  /// zugänglich ist.
  Future<DriveEintrag?> stand(String id) async {
    try {
      final f = await driveAufruf(
        () => api.files.get(id, $fields: '$_felder,trashed'),
      );
      if (f is! drive.File || (f.trashed ?? false)) return null;
      return DriveEintrag.aus(f);
    } on DriveNichtGefunden {
      return null;
    }
  }

  /// Inhalt einer Datei; Google-Dokumente als PDF.
  Future<Uint8List> inhalt(DriveEintrag e) async {
    final antwort = await driveAufruf(
      () async => e.istGoogleDokument
          ? await api.files.export(
              e.id,
              'application/pdf',
              downloadOptions: drive.DownloadOptions.fullMedia,
            )
          : await api.files.get(
              e.id,
              downloadOptions: drive.DownloadOptions.fullMedia,
            ),
    );
    if (antwort is! drive.Media) throw const DriveNichtGefunden();
    final teile = BytesBuilder(copy: false);
    await antwort.stream.forEach(teile.add);
    return teile.takeBytes();
  }

  /// Pfad in „Meine Ablage“ (z. B. `Uni/Entwerfen 3/Plan.dwg`), um die
  /// Datei über Google Drive für Desktop zu öffnen. Null, wenn sie nicht
  /// in „Meine Ablage“ liegt (z. B. nur freigegeben).
  Future<String?> pfad(DriveEintrag e) async {
    final teile = <String>[e.name];
    var eltern = e.eltern;
    for (var i = 0; eltern != null && i < 30; i++) {
      final id = eltern;
      final f = await driveAufruf(
        () => api.files.get(id, $fields: 'id,name,parents'),
      );
      if (f is! drive.File) return null;
      final hoeher = f.parents?.firstOrNull;
      if (hoeher == null) {
        // Oben angekommen: Das ist „Meine Ablage“ selbst.
        return teile.reversed.join('/');
      }
      teile.add(f.name ?? '');
      eltern = hoeher;
    }
    return null;
  }

  /// Vorschaubild von Google; null ohne Bild oder bei Fehlern.
  Future<Uint8List?> vorschaubild(DriveEintrag e) async {
    final v = e.vorschau;
    if (v == null) return null;
    try {
      final r = await client
          .get(Uri.parse(v))
          .timeout(const Duration(seconds: 15));
      return r.statusCode == 200 ? r.bodyBytes : null;
    } on Object {
      return null;
    }
  }
}
