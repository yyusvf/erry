import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:erry/drive/drive_dialog.dart';
import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'rahmen_test.dart' show beenden, starten, warten;

/// Drive-Browser (PHASE-3.md, Schritt 5): Dialog und Drive-Zeichen.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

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
      'webViewLink': 'https://drive.google.com/file/d/plan/view',
      'parents': ['uni'],
    },
  };
  final client = MockClient((r) async {
    const json = {'content-type': 'application/json'};
    final id = r.url.pathSegments.last;
    if (id == 'files') {
      final q = r.url.queryParameters['q']!;
      final eltern = q.contains("'root'") ? 'wurzel' : 'uni';
      return http.Response(
        jsonEncode({
          'files': [
            for (final f in dateien.values)
              if ((f['parents'] as List?)?.contains(eltern) ?? false) f,
          ],
        }),
        200,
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
    return http.Response(jsonEncode(dateien[id]), 200, headers: json);
  });

  testWidgets('Drive-Browser: Ordner öffnen, Datei wählen, verknüpfen', (
    t,
  ) async {
    final (daten, _) = await starten(t);
    final browser = DriveBrowser(drive.DriveApi(client), client);
    final ergebnis = driveBrowserZeigen(
      t.element(find.text('Heute').first),
      browser,
    );
    await warten(t);
    expect(find.text('Aus Google Drive'), findsOneWidget);
    expect(find.byKey(const ValueKey('drive:Uni')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('drive:Uni')));
    await warten(t);
    expect(find.text('Plan.dwg'), findsOneWidget);
    expect(find.textContaining('2,3 MB'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('drive:Plan.dwg')));
    await warten(t);
    await t.tap(find.text('Verknüpfen'));
    await warten(t);
    await warten(t);
    final r = (await t.runAsync(() => ergebnis))!;
    expect(r.verknuepft, isTrue);
    expect(r.dateien.single.pfad, 'Uni/Plan.dwg');
    expect(r.dateien.single.inhalt, [1, 2, 3]);
    expect(r.dateien.single.eintrag.version, '7');
    expect(find.text('Aus Google Drive'), findsNothing);
    expect(t.takeException(), isNull);
    await beenden(t, daten);
  });

  test('Verknüpfte Karten tragen das Drive-Zeichen', () {
    const e = BoardElement(
      id: 'a',
      seiteId: 's',
      art: ElementArt.datei,
      x: 0,
      y: 0,
      breite: 1,
      hoehe: 1,
      reihenfolge: 'a',
      inhalt: 'Plan.dwg',
      stil: {'bytes': 2400000, 'driveId': 'plan'},
    );
    expect(ElementStil.verknuepft(e), isTrue);
    expect(ElementStil.dateiZeileVon(e), '2,3 MB · Drive ↗');
    expect(ElementStil.nurInhalt, contains(ElementStil.driveId));
  });
}
