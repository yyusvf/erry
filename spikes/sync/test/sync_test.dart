import 'dart:math' as math;

import 'package:sync/sync.dart';
import 'package:test/test.dart';

void main() {
  group('Zeitlogik', () {
    test('neue Änderungen werden immer später, auch bei stehender Uhr', () {
      final uhr = HlcUhr('a', () => 1000);
      final x = uhr.jetzt();
      final y = uhr.jetzt();
      expect(y > x, isTrue);
    });

    test('eine nachgehende Uhr überholt keine empfangene Änderung', () {
      final schnell = HlcUhr('a', () => 1000000);
      final langsam = HlcUhr('b', () => 10);
      final fremd = schnell.jetzt();
      langsam.empfangen(fremd);
      expect(langsam.jetzt() > fremd, isTrue);
    });
  });

  test('pro Feld gewinnt die neueste Änderung', () async {
    final ablage = SpeicherAblage();
    var t = 0;
    final a = Geraet('a', ablage, wanduhr: () => t);
    final b = Geraet('b', ablage, wanduhr: () => t);
    t = 1;
    a.setzen('aufgabe', '1', 'titel', 'Grundriss');
    t = 2;
    b.setzen('aufgabe', '1', 'titel', 'Grundriss M 1:50');
    b.setzen('aufgabe', '1', 'erledigt', true);
    await a.abgleichen();
    await b.abgleichen();
    await a.abgleichen();
    expect(a.lesen('aufgabe', '1', 'titel'), 'Grundriss M 1:50');
    expect(a.lesen('aufgabe', '1', 'erledigt'), true);
    expect(a.fingerabdruck, b.fingerabdruck);
  });

  test('Konfliktkopie: dieselbe Text-Seite offline auf zwei Geräten', () async {
    final ablage = SpeicherAblage();
    var t = 0;
    final mac = Geraet('mac', ablage, wanduhr: () => t);
    final pc = Geraet('pc', ablage, wanduhr: () => t);
    t = 1;
    mac.dokumentSpeichern('seite', 'recherche', 'Lobby 120 m²');
    await mac.abgleichen();
    await pc.abgleichen();
    // Beide offline weiterbearbeiten.
    t = 5;
    mac.dokumentSpeichern('seite', 'recherche', 'Lobby 120 m², Bar 40 m²');
    t = 6;
    pc.dokumentSpeichern('seite', 'recherche', 'Lobby 130 m²');
    for (var i = 0; i < 2; i++) {
      await mac.abgleichen();
      await pc.abgleichen();
    }
    for (final g in [mac, pc]) {
      expect(g.dokument('seite', 'recherche'), 'Lobby 130 m²');
      expect(g.konfliktkopien('seite', 'recherche'), [
        'Lobby 120 m², Bar 40 m²',
      ]);
    }
    // Wird die Gewinnerfassung weiterbearbeitet, bleibt die Kopie erhalten.
    t = 9;
    mac.dokumentSpeichern('seite', 'recherche', 'Lobby 130 m², Bar 40 m²');
    await mac.abgleichen();
    await pc.abgleichen();
    expect(pc.dokument('seite', 'recherche'), 'Lobby 130 m², Bar 40 m²');
    expect(pc.konfliktkopien('seite', 'recherche'), hasLength(1));
    expect(mac.fingerabdruck, pc.fingerabdruck);
  });

  test('3 Geräte, 10 000 zufällige Änderungen, offline und durcheinander – '
      'am Ende überall derselbe Stand', () async {
    for (final seed in [1, 2, 3, 4, 5]) {
      final rnd = math.Random(seed);
      final ablage = SpeicherAblage();
      var echteZeit = 1700000000000;
      // Jede Geräte-Uhr geht anders falsch: bis zu ±2 Stunden.
      final versatz = {
        'mac': rnd.nextInt(14400000) - 7200000,
        'pc': rnd.nextInt(14400000) - 7200000,
        'iphone': rnd.nextInt(14400000) - 7200000,
      };
      final geraete = [
        for (final n in versatz.keys)
          Geraet(n, ablage, wanduhr: () => echteZeit + versatz[n]!),
      ];
      final online = {for (final g in geraete) g.name: true};

      for (var i = 0; i < 10000; i++) {
        echteZeit += rnd.nextInt(2000);
        final g = geraete[rnd.nextInt(3)];
        final id = '${rnd.nextInt(40)}';
        switch (rnd.nextInt(10)) {
          case 0:
            g.loeschen('element', id);
          case 1:
          case 2:
            g.dokumentSpeichern('seite', '${rnd.nextInt(5)}', 'Text $i');
          default:
            g.setzen(
              'element',
              id,
              ['x', 'y', 'farbe', 'text'][rnd.nextInt(4)],
              rnd.nextInt(1000),
            );
        }
        // Ab und zu offline gehen oder abgleichen.
        if (rnd.nextInt(50) == 0) {
          online[g.name] = !online[g.name]!;
        }
        if (online[g.name]! && rnd.nextInt(8) == 0) {
          await g.abgleichen();
        }
      }
      // Am Ende alle wieder online, zweimal rundum abgleichen.
      for (var r = 0; r < 2; r++) {
        for (final g in geraete) {
          await g.abgleichen();
        }
      }
      final f = geraete.first.fingerabdruck;
      expect(f, isNotEmpty);
      for (final g in geraete.skip(1)) {
        expect(g.fingerabdruck, f, reason: 'Durchlauf $seed, ${g.name}');
      }
    }
  });

  test('ein neues Gerät bekommt alles, nichts geht verloren', () async {
    final ablage = SpeicherAblage();
    final a = Geraet('a', ablage);
    for (var i = 0; i < 500; i++) {
      a.setzen('element', '$i', 'x', i);
    }
    a.loeschen('element', '7');
    await a.abgleichen();
    final neu = Geraet('neu', ablage);
    await neu.abgleichen();
    expect(neu.lesen('element', '499', 'x'), 499);
    // Gelöscht heißt: im Papierkorb, der Inhalt ist noch da.
    expect(neu.lesen('element', '7', feldGeloescht), true);
    expect(neu.lesen('element', '7', 'x'), 7);
    expect(neu.fingerabdruck, a.fingerabdruck);
  });

  test(
    'Neustart: Gerät kennt seine alten Änderungen und nummeriert weiter',
    () async {
      final ablage = SpeicherAblage();
      final a = Geraet('mac', ablage);
      a.setzen('aufgabe', '1', 'titel', 'Grundriss');
      await a.abgleichen();
      final b = Geraet('pc', ablage);
      b.setzen('aufgabe', '2', 'titel', 'Collage');
      await b.abgleichen();

      // „mac“ startet neu: neues Objekt, gleicher Name, leerer Speicher.
      final neu = Geraet('mac', ablage);
      await neu.starten();
      expect(neu.lesen('aufgabe', '1', 'titel'), 'Grundriss');
      expect(neu.lesen('aufgabe', '2', 'titel'), 'Collage');
      neu.setzen('aufgabe', '1', 'erledigt', true);
      await neu.abgleichen(); // darf Bündel 0 nicht überschreiben
      expect(ablage.dateien['mac'], hasLength(2));
      await b.abgleichen();
      expect(b.lesen('aufgabe', '1', 'erledigt'), true);
    },
  );
}
