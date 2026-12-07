import 'dart:convert';

import 'package:erry_drive/erry_drive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Drive-Browser (PHASE-3.md, Schritt 5) gegen ein nachgestelltes Drive.
void main() {
  final dateien = <String, Map<String, Object?>>{
    'uni': {
      'id': 'uni',
      'name': 'Uni',
      'mimeType': DriveEintrag.ordnerMime,
      'parents': ['wurzel'],
    },
    'wurzel': {'id': 'wurzel', 'name': 'Meine Ablage'},
    'plan': {
      'id': 'plan',
      'name': 'Plan.dwg',
      'mimeType': 'image/vnd.dwg',
      'size': '2400000',
      'version': '7',
      'modifiedTime': '2026-12-06T10:00:00Z',
      'webViewLink': 'https://drive.google.com/file/d/plan/view',
      'parents': ['uni'],
    },
    'doc': {
      'id': 'doc',
      'name': 'Notizen',
      'mimeType': 'application/vnd.google-apps.document',
      'version': '3',
      'parents': ['uni'],
    },
  };
  final anfragen = <Uri>[];
  final client = MockClient((r) async {
    anfragen.add(r.url);
    final teile = r.url.pathSegments;
    final json = {'content-type': 'application/json'};
    if (teile.last == 'files') {
      final q = r.url.queryParameters['q']!;
      final treffer = dateien.values.where((f) {
        if (q.contains("'uni' in parents")) {
          return (f['parents'] as List?)?.contains('uni') ?? false;
        }
        if (q.contains('name contains')) {
          return (f['name']! as String).contains('Plan');
        }
        return false;
      });
      return http.Response(
        jsonEncode({'files': treffer.toList()}),
        200,
        headers: json,
      );
    }
    if (teile.last == 'export') {
      expect(r.url.queryParameters['mimeType'], 'application/pdf');
      return http.Response.bytes(
        [37, 80, 68, 70],
        200,
        headers: {'content-type': 'application/pdf'},
      );
    }
    final id = teile.last;
    final f = dateien[id];
    if (f == null) {
      return http.Response(
        jsonEncode({
          'error': {'code': 404, 'message': 'File not found'},
        }),
        404,
        headers: json,
      );
    }
    if (r.url.queryParameters['alt'] == 'media') {
      return http.Response.bytes(
        [1, 2, 3],
        200,
        headers: {'content-type': 'application/octet-stream'},
      );
    }
    return http.Response(jsonEncode(f), 200, headers: json);
  });
  final b = DriveBrowser(drive.DriveApi(client), client);

  test('Ordner, Suche, Stand, Pfad, Inhalt', () async {
    final liste = await b.ordner('uni');
    expect([for (final e in liste) e.name], ['Plan.dwg', 'Notizen']);
    final plan = liste.first;
    expect(plan.bytes, 2400000);
    expect(plan.version, '7');
    expect(plan.istOrdner, isFalse);
    expect(liste.last.istGoogleDokument, isTrue);
    expect(liste.last.dateiname, 'Notizen.pdf');

    expect((await b.suchen("Plan's")).single.id, 'plan');
    expect(anfragen.last.queryParameters['q'], contains(r"Plan\'s"));

    expect((await b.stand('plan'))!.version, '7');
    expect(await b.stand('weg'), isNull);
    expect(await b.pfad(plan), 'Uni/Plan.dwg');
    expect(await b.inhalt(plan), [1, 2, 3]);
    expect(await b.inhalt(liste.last), [37, 80, 68, 70]);
  });
}
