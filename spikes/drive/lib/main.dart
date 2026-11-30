import 'dart:convert';
import 'dart:io';

import 'package:erry_ui/erry_ui.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'sync_test_ansicht.dart';

/// Phase 0, Schritt 5: Google-Login und Drive (docs/PHASE-0.md).
/// Wird nicht in die eigentliche App übernommen.
///
/// Zugangsdaten kommen beim Bauen aus google_oauth.json
/// (`--dart-define-from-file=google_oauth.json`) und stehen nie im Code.
const _clientId = String.fromEnvironment('desktopClientId');
const _clientSecret = String.fromEnvironment('desktopClientSecret');
const _iosClientId = String.fromEnvironment('iosClientId');

/// Erry-eigene Dateien plus Lesen bestehender Dateien (KONZEPT.md, 10).
const _scopes = [
  drive.DriveApi.driveFileScope,
  drive.DriveApi.driveReadonlyScope,
];

void main() => runApp(const DriveApp());

class DriveApp extends StatelessWidget {
  const DriveApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Erry Drive',
    color: ErryColors.light.text1,
    debugShowCheckedModeBanner: false,
    builder: (context, _) => ErryThemeScope(
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: ErryText.oberflaeche.copyWith(
            color: ErryTheme.of(context).text1,
          ),
          child: const DriveSeite(),
        ),
      ),
    ),
  );
}

class DriveSeite extends StatefulWidget {
  const DriveSeite({super.key});

  @override
  State<DriveSeite> createState() => _DriveSeiteState();
}

class _DriveSeiteState extends State<DriveSeite> {
  final List<(bool, String)> _protokoll = [];
  http.Client? _client;
  DateTime? _angemeldetSeit;
  bool _laeuft = false;

  ClientId get _id => ClientId(_clientId, _clientSecret);

  // Phase 0: Anmeldung als Datei im geschützten App-Ordner.
  // Phase 1: im Schlüsselbund bzw. in der Windows-Anmeldeinformationsverwaltung.
  Future<File> get _datei async {
    final o = await getApplicationSupportDirectory();
    return File('${o.path}/anmeldung.json');
  }

  @override
  void initState() {
    super.initState();
    _gespeicherteAnmeldung();
  }

  void _log(String t, {bool ok = true}) =>
      setState(() => _protokoll.add((ok, t)));

  Future<void> _gespeicherteAnmeldung() async {
    if (Platform.isIOS) {
      await GoogleSignIn.instance.initialize(clientId: _iosClientId);
      _client = await _iosClient(interaktiv: false);
      _log(
        _client == null
            ? 'Noch nicht angemeldet.'
            : 'Gespeicherte Anmeldung geladen (iPhone).',
      );
      if (_client != null) await _pruefen();
      return;
    }
    if (_clientId.isEmpty) {
      _log(
        'Keine Zugangsdaten eingebaut (google_oauth.json fehlt).',
        ok: false,
      );
      return;
    }
    final f = await _datei;
    if (!f.existsSync()) {
      _log('Noch nicht angemeldet.');
      return;
    }
    final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    final cred = AccessCredentials.fromJson(
      j['credentials'] as Map<String, dynamic>,
    );
    _angemeldetSeit = DateTime.parse(j['seit'] as String);
    _client = _merken(autoRefreshingClient(_id, cred, http.Client()));
    final tage = DateTime.now().difference(_angemeldetSeit!).inHours / 24;
    _log(
      'Gespeicherte Anmeldung von ${_datum(_angemeldetSeit!)} geladen '
      '(${tage.toStringAsFixed(1)} Tage alt).',
    );
    await _pruefen();
  }

  AutoRefreshingAuthClient _merken(AutoRefreshingAuthClient c) {
    c.credentialUpdates.listen((cred) async {
      final f = await _datei;
      await f.writeAsString(
        jsonEncode({
          'seit': (_angemeldetSeit ?? DateTime.now()).toIso8601String(),
          'credentials': cred.toJson(),
        }),
      );
    });
    return c;
  }

  /// iPhone: kein Browser-Rücksprung über localhost möglich, daher der
  /// Google-eigene Anmeldeweg. Die Anmeldung merkt sich iOS im Schlüsselbund.
  Future<http.Client?> _iosClient({required bool interaktiv}) async {
    final s = GoogleSignIn.instance;
    var konto = await s.attemptLightweightAuthentication();
    if (konto == null && interaktiv) {
      konto = await s.authenticate(scopeHint: _scopes);
    }
    if (konto == null) return null;
    var auth = await konto.authorizationClient.authorizationForScopes(_scopes);
    if (auth == null && interaktiv) {
      auth = await konto.authorizationClient.authorizeScopes(_scopes);
    }
    return auth?.authClient(scopes: _scopes);
  }

  Future<void> _anmelden() async {
    setState(() => _laeuft = true);
    if (Platform.isIOS) {
      try {
        _client = await _iosClient(interaktiv: true);
        _log(_client == null ? 'Anmeldung abgebrochen.' : 'Angemeldet.');
        await _pruefen();
      } catch (e) {
        _log('Anmeldung fehlgeschlagen: $e', ok: false);
      } finally {
        setState(() => _laeuft = false);
      }
      return;
    }
    try {
      final c = await clientViaUserConsent(
        _id,
        _scopes,
        (url) => launchUrl(Uri.parse(url)),
      );
      _angemeldetSeit = DateTime.now();
      final f = await _datei;
      await f.writeAsString(
        jsonEncode({
          'seit': _angemeldetSeit!.toIso8601String(),
          'credentials': c.credentials.toJson(),
        }),
      );
      _client = _merken(c);
      _log('Angemeldet. Die Anmeldung ist gespeichert.');
      await _pruefen();
    } catch (e) {
      _log('Anmeldung fehlgeschlagen: $e', ok: false);
    } finally {
      setState(() => _laeuft = false);
    }
  }

  Future<void> _abmelden() async {
    _client?.close();
    _client = null;
    if (Platform.isIOS) await GoogleSignIn.instance.signOut();
    final f = await _datei;
    if (f.existsSync()) await f.delete();
    _log('Abgemeldet.');
  }

  /// Die vier Aktionen aus PHASE-0.md, Schritt 5.
  Future<void> _pruefen() async {
    final c = _client;
    if (c == null) return;
    setState(() => _laeuft = true);
    final api = drive.DriveApi(c);
    try {
      // 1) Dateien auflisten.
      final sw = Stopwatch()..start();
      final liste = await api.files.list(
        q: 'trashed = false',
        pageSize: 100,
        orderBy: 'modifiedTime desc',
        $fields: 'files(id,name,mimeType,size)',
      );
      final dateien = liste.files ?? [];
      _log(
        '1. Dateien aufgelistet: ${dateien.length} (${sw.elapsedMilliseconds} ms).',
      );

      // 2) Eine echte Datei herunterladen (keine Google-Docs, keine Ordner).
      final echt = dateien.where(
        (f) =>
            !(f.mimeType ?? '').startsWith('application/vnd.google-apps') &&
            f.size != null,
      );
      if (echt.isEmpty) {
        _log(
          '2. Keine herunterladbare Datei unter den neuesten 20.',
          ok: false,
        );
      } else {
        // Die größte Datei bis 25 MB – damit wirklich etwas übertragen wird.
        final passend = echt
            .where((f) => int.parse(f.size!) <= 25 * 1024 * 1024)
            .toList();
        final f = (passend.isEmpty ? echt.toList() : passend).reduce(
          (a, b) => int.parse(a.size!) >= int.parse(b.size!) ? a : b,
        );
        sw.reset();
        final media = await api.files.get(
          f.id!,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;
        var bytes = 0;
        await for (final teil in media.stream) {
          bytes += teil.length;
        }
        _log(
          '2. Heruntergeladen: ${(bytes / 1048576).toStringAsFixed(1)} MB '
          'in ${sw.elapsedMilliseconds} ms '
          '(${(bytes / 1048576 / (sw.elapsedMilliseconds / 1000)).toStringAsFixed(1)} MB/s).',
        );
      }

      // 3) Im Erry-Ordner eine Datei anlegen.
      final ordner = await _erryOrdner(api);
      final inhalt = jsonEncode({
        'test': 'Erry Phase 0',
        'zeit': DateTime.now().toIso8601String(),
      });
      sw.reset();
      final neu = await api.files.create(
        drive.File(name: 'erry-test.json', parents: [ordner]),
        uploadMedia: drive.Media(
          Stream.value(utf8.encode(inhalt)),
          utf8.encode(inhalt).length,
          contentType: 'application/json',
        ),
      );
      _log('3. Im Ordner „Erry“ angelegt (${sw.elapsedMilliseconds} ms).');

      // 4) Wieder lesen und vergleichen.
      final zurueck = await api.files.get(
        neu.id!,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      final gelesen = await utf8.decodeStream(zurueck.stream);
      _log(
        gelesen == inhalt
            ? '4. Wieder gelesen, Inhalt stimmt.'
            : '4. Wieder gelesen, Inhalt weicht ab!',
        ok: gelesen == inhalt,
      );
      // Aufräumen: Testdatei in den Papierkorb (nicht endgültig löschen).
      await api.files.update(drive.File(trashed: true), neu.id!);
    } catch (e) {
      _log('Fehler: $e', ok: false);
    } finally {
      setState(() => _laeuft = false);
    }
  }

  Future<String> _erryOrdner(drive.DriveApi api) async {
    final r = await api.files.list(
      q:
          "name = 'Erry' and mimeType = 'application/vnd.google-apps.folder' "
          'and trashed = false',
      $fields: 'files(id)',
    );
    final da = r.files ?? [];
    if (da.isNotEmpty) return da.first.id!;
    final o = await api.files.create(
      drive.File(name: 'Erry', mimeType: 'application/vnd.google-apps.folder'),
    );
    return o.id!;
  }

  String _datum(DateTime d) =>
      '${d.day}.${d.month}.${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = ErryTheme.of(context);
    Widget knopf(String t, VoidCallback f) => GestureDetector(
      onTap: _laeuft ? null : f,
      child: Container(
        margin: const EdgeInsets.only(right: ErrySpace.x2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: c.karte,
          borderRadius: BorderRadius.circular(ErryRadius.s),
          boxShadow: ErryShadow.aktivKarte,
        ),
        child: Text(t),
      ),
    );
    return ColoredBox(
      color: c.flaeche,
      // Auf dem iPhone nicht unter Statusleiste und Home-Balken rutschen.
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(ErrySpace.x8),
          children: [
            Text('Google Drive', style: ErryText.projekttitel),
            const SizedBox(height: ErrySpace.x4),
            Row(
              children: [
                if (_client == null)
                  knopf('Mit Google anmelden', _anmelden)
                else ...[
                  knopf('Nochmal prüfen', _pruefen),
                  knopf('Abmelden', _abmelden),
                ],
                if (_laeuft) Text('läuft …', style: TextStyle(color: c.text3)),
              ],
            ),
            const SizedBox(height: ErrySpace.x6),
            if (_client != null) ...[
              const SizedBox(height: ErrySpace.x2),
              SyncTestAnsicht(api: drive.DriveApi(_client!)),
              const SizedBox(height: ErrySpace.x8),
              Text(
                'Protokoll Drive-Prüfung',
                style: ErryText.zwischenueberschrift,
              ),
              const SizedBox(height: ErrySpace.x2),
            ],
            for (final (ok, t) in _protokoll)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  t,
                  style: ErryText.fliesstext.copyWith(
                    color: ok ? c.text1 : c.ueberfaellig,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
