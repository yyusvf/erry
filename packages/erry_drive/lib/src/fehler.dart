import 'dart:async';
import 'dart:io';

import 'package:erry_data/erry_data.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:http/http.dart' as http;

/// Fehler rund um Google Drive, mit einer Meldung, die man versteht
/// (PHASE-1.md, Schritt 3).
sealed class DriveFehler implements Exception {
  const DriveFehler();

  /// Kurze Meldung für die Oberfläche.
  String get meldung;

  @override
  String toString() => meldung;
}

/// Keine Verbindung. Der Sync behandelt das wie „Ablage nicht erreichbar“:
/// Änderungen warten lokal.
class DriveOffline extends AblageNichtErreichbar implements DriveFehler {
  const DriveOffline();

  @override
  String get meldung =>
      'Keine Verbindung zu Google Drive. Deine Änderungen warten lokal.';
}

class AnmeldungAbgelaufen implements DriveFehler {
  const AnmeldungAbgelaufen();

  @override
  String get meldung =>
      'Deine Google-Anmeldung ist abgelaufen. Bitte melde dich neu an.';
}

class DriveVoll implements DriveFehler {
  const DriveVoll();

  @override
  String get meldung =>
      'Dein Google Drive ist voll. Erry kann nichts mehr hochladen, bis '
      'wieder Platz ist.';
}

/// Die Datei gibt es nicht (mehr) oder sie ist nicht mehr zugänglich.
class DriveNichtGefunden implements DriveFehler {
  const DriveNichtGefunden();

  @override
  String get meldung => 'Die Datei ist in Google Drive nicht mehr zu finden.';
}

class DriveSonstiges implements DriveFehler {
  const DriveSonstiges(this.ursache);

  final Object ursache;

  @override
  String get meldung => 'Google Drive meldet einen Fehler: $ursache';
}

/// Führt einen Drive-Aufruf aus und übersetzt Fehler in [DriveFehler].
Future<T> driveAufruf<T>(Future<T> Function() f) async {
  try {
    return await f();
  } on SocketException {
    throw const DriveOffline();
  } on http.ClientException {
    throw const DriveOffline();
  } on TimeoutException {
    throw const DriveOffline();
  } on AccessDeniedException {
    throw const AnmeldungAbgelaufen();
  } on drive.DetailedApiRequestError catch (e) {
    if (e.status == 401) throw const AnmeldungAbgelaufen();
    if (e.status == 404) throw const DriveNichtGefunden();
    final grund = e.errors.map((x) => x.reason).join(',');
    if (e.status == 403 && grund.contains('storageQuotaExceeded')) {
      throw const DriveVoll();
    }
    if (e.status == 403 && grund.contains('RateLimitExceeded')) {
      // Zu viele Anfragen auf einmal: wie offline behandeln, später nochmal.
      throw const DriveOffline();
    }
    if ((e.status ?? 0) >= 500) throw const DriveOffline();
    throw DriveSonstiges(e.message ?? e.status ?? e);
  }
}
