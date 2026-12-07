import 'dart:convert';
import 'dart:io';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'fehler.dart';

/// Zugangsdaten des Google-Projekts „Erry“ (docs/ANLEITUNG-GOOGLE.md).
/// Kommen beim Bauen aus google_oauth.json, nie aus dem Code.
class GoogleProjekt {
  const GoogleProjekt({
    required this.desktopClientId,
    required this.desktopClientSecret,
    required this.iosClientId,
  });

  /// Aus `--dart-define-from-file=google_oauth.json`.
  const GoogleProjekt.ausUmgebung()
    : desktopClientId = const String.fromEnvironment('desktopClientId'),
      desktopClientSecret = const String.fromEnvironment('desktopClientSecret'),
      iosClientId = const String.fromEnvironment('iosClientId');

  final String desktopClientId;
  final String desktopClientSecret;
  final String iosClientId;

  bool get vollstaendig => Platform.isIOS
      ? iosClientId.isNotEmpty
      : desktopClientId.isNotEmpty && desktopClientSecret.isNotEmpty;
}

/// Berechtigungen (KONZEPT.md, 10): eigene Dateien plus Lesen der
/// bestehenden Dateien für den Drive-Browser.
const driveBerechtigungen = [
  drive.DriveApi.driveFileScope,
  drive.DriveApi.driveReadonlyScope,
];

/// Anmeldung bei Google (PHASE-1.md, Schritt 3).
///
/// - Mac und Windows: über den Browser, Rücksprung über localhost
/// - iPhone: über Google Sign-In
/// - Die Anmeldung liegt im Schlüsselbund (Mac, iPhone) bzw. in der
///   Windows-Anmeldeinformationsverwaltung – nie in einer einfachen Datei.
class GoogleZugang {
  GoogleZugang(this.projekt, {FlutterSecureStorage? speicher})
    : _speicher =
          speicher ??
          const FlutterSecureStorage(
            // Klassischer Schlüsselbund: braucht keine besondere
            // Signatur-Berechtigung.
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          );

  final GoogleProjekt projekt;
  final FlutterSecureStorage _speicher;
  http.Client? _client;
  DateTime? _seit;

  static const _schluessel = 'erry.google.anmeldung';

  bool get angemeldet => _client != null;

  /// Seit wann die Anmeldung besteht (für den 7-Tage-Test).
  DateTime? get angemeldetSeit => _seit;

  ClientId get _desktopId =>
      ClientId(projekt.desktopClientId, projekt.desktopClientSecret);

  /// Angemeldeter Zugang (z. B. für Vorschaubilder von Google).
  http.Client? get client => _client;

  /// Drive-Zugriff, nur wenn angemeldet.
  drive.DriveApi? get driveApi =>
      _client == null ? null : drive.DriveApi(_client!);

  /// Beim Start: gespeicherte Anmeldung wiederherstellen, ohne Fenster.
  Future<bool> wiederherstellen() async {
    if (Platform.isIOS) {
      await GoogleSignIn.instance.initialize(clientId: projekt.iosClientId);
      _client = await _iosClient(interaktiv: false);
      return _client != null;
    }
    final text = await _speicher.read(key: _schluessel);
    if (text == null) return false;
    final j = jsonDecode(text) as Map<String, dynamic>;
    _seit = DateTime.parse(j['seit'] as String);
    final cred = AccessCredentials.fromJson(
      j['credentials'] as Map<String, dynamic>,
    );
    _client = _merken(autoRefreshingClient(_desktopId, cred, http.Client()));
    return true;
  }

  /// Anmelden mit Fenster (Browser bzw. Google Sign-In).
  Future<void> anmelden() async {
    if (Platform.isIOS) {
      final c = await _iosClient(interaktiv: true);
      if (c == null) throw const AnmeldungAbgelaufen();
      _client = c;
      _seit = DateTime.now();
      return;
    }
    final c = await driveAufruf(
      () => clientViaUserConsent(
        _desktopId,
        driveBerechtigungen,
        (url) => launchUrl(Uri.parse(url)),
      ),
    );
    _seit = DateTime.now();
    await _speichern(c.credentials);
    _client = _merken(c);
  }

  Future<void> abmelden() async {
    _client?.close();
    _client = null;
    _seit = null;
    await _speicher.delete(key: _schluessel);
    if (Platform.isIOS) await GoogleSignIn.instance.signOut();
  }

  AutoRefreshingAuthClient _merken(AutoRefreshingAuthClient c) {
    // Erneuerte Zugangsdaten sofort sichern.
    c.credentialUpdates.listen(_speichern);
    return c;
  }

  Future<void> _speichern(AccessCredentials cred) => _speicher.write(
    key: _schluessel,
    value: jsonEncode({
      'seit': (_seit ?? DateTime.now()).toIso8601String(),
      'credentials': cred.toJson(),
    }),
  );

  Future<http.Client?> _iosClient({required bool interaktiv}) async {
    final s = GoogleSignIn.instance;
    var konto = await s.attemptLightweightAuthentication();
    if (konto == null && interaktiv) {
      konto = await s.authenticate(scopeHint: driveBerechtigungen);
    }
    if (konto == null) return null;
    var auth = await konto.authorizationClient.authorizationForScopes(
      driveBerechtigungen,
    );
    if (auth == null && interaktiv) {
      auth = await konto.authorizationClient.authorizeScopes(
        driveBerechtigungen,
      );
    }
    return auth?.authClient(scopes: driveBerechtigungen);
  }
}
