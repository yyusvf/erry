import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:erry/aktualisierung.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final installer = utf8.encode('MZ so tun als ob');
  Map<String, Object?> release(String tag, {String? digest, String? host}) => {
    'tag_name': tag,
    'draft': false,
    'prerelease': false,
    'assets': [
      {
        'name': 'quelle.zip',
        'browser_download_url': 'https://github.com/x.zip',
      },
      {
        'name': 'Erry-Setup-${tag.substring(1)}.exe',
        'browser_download_url':
            'https://${host ?? 'github.com'}/yyusvf/erry/releases/download/$tag/Erry-Setup.exe',
        'size': installer.length,
        'digest': ?digest,
      },
    ],
  };

  MockClient github(Map<String, Object?> r) => MockClient((anfrage) async {
    if (anfrage.url.host == 'api.github.com') {
      return http.Response(jsonEncode(r), 200);
    }
    return http.Response.bytes(installer, 200);
  });

  test('Versionen vergleichen', () {
    expect(Aktualisierung.istNeuer('0.10.0', '0.9.2'), isTrue);
    expect(Aktualisierung.istNeuer('v0.4.1', '0.4.0'), isTrue);
    expect(Aktualisierung.istNeuer('0.4.0', '0.4.0+3'), isFalse);
    expect(Aktualisierung.istNeuer('0.3.9', '0.4.0'), isFalse);
  });

  test(
    'Ohne eigene Version (Mac, lokale Builds) bleibt der Updater aus',
    () async {
      final a = Aktualisierung(client: github(release('v9.0.0')), version: '');
      await a.pruefen();
      expect(a.zustand.phase, UpdatePhase.keins);
    },
  );

  test('Neue Version: laden, Prüfsumme prüfen, installieren', () async {
    File? gestartet;
    final a = Aktualisierung(
      client: github(
        release('v0.5.0', digest: 'sha256:${sha256.convert(installer)}'),
      ),
      version: '0.4.0',
      installieren: (f) async => gestartet = f,
    );
    await a.pruefen();
    expect(a.zustand.phase, UpdatePhase.verfuegbar);
    expect(a.zustand.angebot!.version, '0.5.0');
    await a.aktualisieren();
    expect(gestartet, isNotNull);
    expect(await gestartet!.readAsBytes(), installer);
    expect(a.zustand.anteil, 1);
    await gestartet!.delete();
  });

  test('Falsche Prüfsumme: nichts wird installiert', () async {
    var gestartet = false;
    final a = Aktualisierung(
      client: github(release('v0.5.0', digest: 'sha256:${'0' * 64}')),
      version: '0.4.0',
      installieren: (_) async => gestartet = true,
    );
    await a.pruefen();
    await a.aktualisieren();
    expect(gestartet, isFalse);
    expect(a.zustand.phase, UpdatePhase.fehler);
  });

  test('Gleiche Version oder fremde Download-Adresse: kein Update', () async {
    final gleich = Aktualisierung(
      client: github(release('v0.4.0')),
      version: '0.4.0',
    );
    await gleich.pruefen();
    expect(gleich.zustand.phase, UpdatePhase.keins);
    final fremd = Aktualisierung(
      client: github(release('v0.5.0', host: 'boese.example')),
      version: '0.4.0',
    );
    await fremd.pruefen();
    expect(fremd.zustand.phase, UpdatePhase.keins);
  });
}
