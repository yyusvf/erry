// Simuliert ein zweites Gerät für den Sync-Test (Phase 0, Schritt 6).
// Nutzt die gespeicherte Anmeldung der Drive-App auf diesem Mac.
//
// Start: dart run tool/zweites_geraet.dart <pfad/zu/anmeldung.json> <oauth.json>
import 'dart:convert';
import 'dart:io';

import 'package:drive/drive_ablage.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:sync/sync.dart';

Future<void> main(List<String> args) async {
  final anmeldung = jsonDecode(File(args[0]).readAsStringSync()) as Map;
  final oauth = jsonDecode(File(args[1]).readAsStringSync()) as Map;
  final client = autoRefreshingClient(
    ClientId(
      oauth['desktopClientId'] as String,
      oauth['desktopClientSecret'] as String,
    ),
    AccessCredentials.fromJson(
      (anmeldung['credentials'] as Map).cast<String, dynamic>(),
    ),
    http.Client(),
  );
  final ablage = DriveAblage(drive.DriveApi(client));
  final g = Geraet('skript-pc', ablage);
  final sw = Stopwatch()..start();
  await g.starten();
  final vorhanden = [
    for (final id in g.ids('aufgabe'))
      if (g.lesen('aufgabe', id, feldGeloescht) != true)
        g.lesen('aufgabe', id, 'titel'),
  ];
  stdout.writeln('Start in ${sw.elapsedMilliseconds} ms, sieht: $vorhanden');
  g.setzen(
    'aufgabe',
    'skript-${DateTime.now().millisecondsSinceEpoch}',
    'titel',
    'Vom zweiten Gerät (Skript)',
  );
  sw.reset();
  await g.hochladen();
  stdout.writeln(
    'Hochgeladen in ${sw.elapsedMilliseconds} ms '
    '(${ablage.anfragen} Drive-Anfragen insgesamt).',
  );
  client.close();
}
