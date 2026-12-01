// Test gegen das echte Google Drive des Nutzers, in einem eigenen
// Testordner, der danach in den Papierkorb kommt. Läuft nur lokal, wenn
// diese Umgebungsvariablen gesetzt sind:
//   ERRY_OAUTH      Pfad zu google_oauth.json
//   ERRY_ANMELDUNG  Pfad zu einer gespeicherten Anmeldung (JSON mit
//                   „credentials“), z. B. aus der Drive-App von Phase 0
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

void main() {
  final oauth = Platform.environment['ERRY_OAUTH'];
  final anmeldung = Platform.environment['ERRY_ANMELDUNG'];
  final ohne = oauth == null || anmeldung == null;

  test(
    'Sync über das echte Drive: zwei Geräte, Stände, Aufräumen',
    () async {
      final o = jsonDecode(File(oauth!).readAsStringSync()) as Map;
      final a = jsonDecode(File(anmeldung!).readAsStringSync()) as Map;
      final client = autoRefreshingClient(
        ClientId(
          o['desktopClientId'] as String,
          o['desktopClientSecret'] as String,
        ),
        AccessCredentials.fromJson(
          (a['credentials'] as Map).cast<String, dynamic>(),
        ),
        http.Client(),
      );
      final api = drive.DriveApi(client);
      final wurzel = 'Erry-Test-${Random().nextInt(1 << 30)}';
      final ablageMac = DriveAblage(api, wurzel: wurzel);
      final ablagePc = DriveAblage(api, wurzel: wurzel);
      try {
        final mac = await ErryDaten.oeffnen(
          ErryDatenbank(NativeDatabase.memory()),
          namensVorschlag: 'mac',
        );
        final pc = await ErryDaten.oeffnen(
          ErryDatenbank(NativeDatabase.memory()),
          namensVorschlag: 'pc',
        );
        final b = await mac.neuerBereich('Uni');
        final p = await mac.neuesProjekt(b.id, 'Entwerfen 3');
        final aufg = await mac.neueAufgabe(p.id, 'Grundriss');
        await mac.sync.starten(ablageMac);
        await pc.sync.starten(ablagePc);
        expect((await pc.aufgaben(p.id).first).single.titel, 'Grundriss');

        await pc.speichernAufgabe(aufg.kopie(erledigtAm: DateTime.now()));
        await pc.sync.abgleichen(ablagePc);
        // Der Mac fragt nur nach Änderungen, statt alles aufzulisten. Drive
        // meldet Änderungen mit etwas Verzögerung – wie im Alltag gleicht der
        // Mac deshalb wiederholt ab.
        final uhr = Stopwatch()..start();
        var versuche = 0;
        var proAbgleich = 0;
        while (true) {
          versuche++;
          final vorher = ablageMac.anfragen;
          await mac.sync.abgleichen(ablageMac);
          proAbgleich = ablageMac.anfragen - vorher;
          if ((await mac.aufgaben(p.id).first).single.erledigt) break;
          expect(uhr.elapsed, lessThan(const Duration(seconds: 60)));
          await Future<void>.delayed(const Duration(seconds: 2));
        }
        expect(proAbgleich, lessThan(8));

        // Leerer Abgleich: nichts Neues, kaum Anfragen.
        final leer = ablageMac.anfragen;
        expect(await mac.sync.abgleichen(ablageMac), 0);
        expect(ablageMac.anfragen - leer, lessThanOrEqualTo(2));

        await mac.sync.standSchreiben(ablageMac);
        await pc.sync.standSchreiben(ablagePc);
        await mac.sync.aufraeumen(ablageMac);

        final neu = await ErryDaten.oeffnen(
          ErryDatenbank(NativeDatabase.memory()),
          namensVorschlag: 'iphone',
        );
        await neu.sync.starten(DriveAblage(api, wurzel: wurzel));
        expect((await neu.aufgaben(p.id).first).single.erledigt, isTrue);
        // ignore: avoid_print
        print(
          'Drive-Anfragen Mac gesamt: ${ablageMac.anfragen}, '
          'pro Abgleich mit Änderung: $proAbgleich, sichtbar nach '
          '${uhr.elapsedMilliseconds} ms und $versuche Abgleichen',
        );
      } finally {
        await ablageMac.wurzelInPapierkorb();
        client.close();
      }
    },
    skip: ohne ? 'Nur lokal mit ERRY_OAUTH und ERRY_ANMELDUNG' : false,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
