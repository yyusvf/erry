import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Updates mit einem Klick (Windows): Erry fragt GitHub nach der neuesten
/// Version, lädt den Installer herunter, prüft ihn und installiert ihn
/// unsichtbar. Danach startet Erry von selbst neu.
///
/// Die eigene Version kommt beim Bauen auf GitHub hinein
/// (`--dart-define=ERRY_VERSION=…`, release.yml). Ohne sie (Mac, lokale
/// Builds, Tests) bleibt der Updater aus.
class Aktualisierung extends ChangeNotifier {
  Aktualisierung({
    http.Client? client,
    String? version,
    this.installieren = installerStarten,
  }) : _client = client ?? http.Client(),
       version = version ?? const String.fromEnvironment('ERRY_VERSION');

  /// Öffentliche Releases des Repos.
  static final quelle = Uri.https(
    'api.github.com',
    '/repos/yyusvf/erry/releases/latest',
  );

  /// Erste Prüfung kurz nach dem Start, danach alle paar Stunden.
  static const ersteVerzoegerung = Duration(seconds: 20);
  static const takt = Duration(hours: 6);

  final http.Client _client;

  /// Version dieser Installation („0.4.0“) oder leer.
  final String version;

  /// Startet den heruntergeladenen Installer (in Tests ersetzt).
  final Future<void> Function(File installer) installieren;

  bool get aktiv => version.isNotEmpty;

  UpdateZustand _zustand = const UpdateZustand.keins();
  UpdateZustand get zustand => _zustand;
  set _z(UpdateZustand z) {
    _zustand = z;
    notifyListeners();
  }

  Timer? _timer;

  /// Nur für Bildtests: Zustand direkt setzen.
  @visibleForTesting
  set zustandFuerTest(UpdateZustand z) => _z = z;

  void starten() {
    if (!aktiv || !Platform.isWindows) return;
    _timer = Timer(ersteVerzoegerung, () {
      unawaited(pruefen());
      _timer = Timer.periodic(takt, (_) => unawaited(pruefen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _client.close();
    super.dispose();
  }

  /// Fragt GitHub nach der neuesten Version. Fehler (offline) bleiben
  /// still: Es gibt dann eben gerade kein Update.
  Future<void> pruefen() async {
    if (!aktiv) return;
    if (_zustand.phase == UpdatePhase.laedt) return;
    try {
      final antwort = await _client
          .get(
            quelle,
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Erry-Updater',
            },
          )
          .timeout(const Duration(seconds: 20));
      if (antwort.statusCode != 200) return;
      final neu = UpdateAngebot.ausRelease(
        jsonDecode(antwort.body) as Map<String, Object?>,
      );
      if (neu == null || !istNeuer(neu.version, version)) {
        if (_zustand.phase == UpdatePhase.verfuegbar) {
          _z = const UpdateZustand.keins();
        }
        return;
      }
      if (_zustand.phase != UpdatePhase.fehler) {
        _z = UpdateZustand.verfuegbar(neu);
      }
    } catch (_) {
      // Offline oder GitHub nicht erreichbar.
    }
  }

  /// Lädt den Installer, prüft seine Prüfsumme und startet ihn.
  Future<void> aktualisieren() async {
    final angebot = _zustand.angebot;
    if (angebot == null || _zustand.phase == UpdatePhase.laedt) return;
    _z = UpdateZustand.laedt(angebot, 0);
    try {
      final ziel = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'Erry-Setup-${angebot.version}.exe',
      );
      final anfrage = http.Request('GET', angebot.adresse)
        ..headers['User-Agent'] = 'Erry-Updater';
      final antwort = await _client.send(anfrage);
      if (antwort.statusCode != 200) {
        throw HttpException('Download: ${antwort.statusCode}');
      }
      final gesamt = antwort.contentLength ?? angebot.groesse;
      final teile = BytesBuilder(copy: false);
      var zuletzt = 0.0;
      await for (final stueck in antwort.stream) {
        teile.add(stueck);
        if (gesamt > 0) {
          final anteil = teile.length / gesamt;
          if (anteil - zuletzt >= 0.01) {
            zuletzt = anteil;
            _z = UpdateZustand.laedt(angebot, anteil);
          }
        }
      }
      final bytes = teile.takeBytes();
      final summe = angebot.sha256;
      if (summe != null && sha256.convert(bytes).toString() != summe) {
        throw const FormatException('Prüfsumme stimmt nicht');
      }
      await ziel.writeAsBytes(bytes, flush: true);
      _z = UpdateZustand.laedt(angebot, 1);
      await installieren(ziel);
    } catch (e) {
      _z = UpdateZustand.fehler(angebot);
    }
  }

  /// Startet den Installer ohne Fenster (Inno Setup) und beendet Erry;
  /// der Installer startet Erry danach neu (erry.iss).
  static Future<void> installerStarten(File installer) async {
    await Process.start(installer.path, const [
      '/VERYSILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      '/CLOSEAPPLICATIONS',
      '/NOCANCEL',
    ], mode: ProcessStartMode.detached);
  }

  /// Ist [neu] eine höhere Version als [alt]? („0.10.0“ > „0.9.2“)
  static bool istNeuer(String neu, String alt) {
    List<int> teile(String v) => [
      for (final t
          in v.replaceFirst(RegExp('^v'), '').split('+').first.split('.'))
        int.tryParse(t) ?? 0,
    ];
    final a = teile(neu);
    final b = teile(alt);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}

enum UpdatePhase { keins, verfuegbar, laedt, fehler }

class UpdateZustand {
  const UpdateZustand.keins()
    : phase = UpdatePhase.keins,
      angebot = null,
      anteil = 0;
  const UpdateZustand.verfuegbar(UpdateAngebot this.angebot)
    : phase = UpdatePhase.verfuegbar,
      anteil = 0;
  const UpdateZustand.laedt(UpdateAngebot this.angebot, this.anteil)
    : phase = UpdatePhase.laedt;
  const UpdateZustand.fehler(UpdateAngebot this.angebot)
    : phase = UpdatePhase.fehler,
      anteil = 0;

  final UpdatePhase phase;
  final UpdateAngebot? angebot;

  /// Fortschritt beim Laden, 0 bis 1.
  final double anteil;
}

/// Neueste Version auf GitHub: Nummer und der Windows-Installer.
class UpdateAngebot {
  const UpdateAngebot({
    required this.version,
    required this.adresse,
    required this.groesse,
    this.sha256,
  });

  final String version;
  final Uri adresse;
  final int groesse;

  /// Prüfsumme, die GitHub zu jeder Datei angibt (ohne „sha256:“).
  final String? sha256;

  /// Liest die Antwort von GitHub; null, wenn kein passender Installer
  /// dabei ist. Nur Downloads von GitHub selbst werden angenommen.
  static UpdateAngebot? ausRelease(Map<String, Object?> r) {
    final tag = r['tag_name'];
    final assets = r['assets'];
    if (tag is! String || assets is! List) return null;
    if (r['draft'] == true || r['prerelease'] == true) return null;
    for (final a in assets.whereType<Map<String, Object?>>()) {
      final name = a['name'];
      final url = a['browser_download_url'];
      if (name is! String || url is! String) continue;
      if (!name.startsWith('Erry-Setup-') || !name.endsWith('.exe')) continue;
      final adresse = Uri.tryParse(url);
      if (adresse == null ||
          adresse.scheme != 'https' ||
          adresse.host != 'github.com') {
        continue;
      }
      final digest = a['digest'];
      return UpdateAngebot(
        version: tag.replaceFirst(RegExp('^v'), ''),
        adresse: adresse,
        groesse: (a['size'] as num?)?.toInt() ?? 0,
        sha256: digest is String && digest.startsWith('sha256:')
            ? digest.substring(7)
            : null,
      );
    }
    return null;
  }
}
