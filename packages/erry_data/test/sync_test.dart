import 'package:erry_core/erry_core.dart';

import 'dart:math';

import 'package:drift/native.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

/// Ein simuliertes Gerät mit eigener Datenbank. Ein „Absturz“ wirft alles im
/// Arbeitsspeicher weg und öffnet die Zugriffsschicht neu – die Datenbank
/// (wie auf der Festplatte) bleibt.
class TestGeraet {
  TestGeraet(this.name, this.uhr);

  final String name;
  final DateTime Function() uhr;
  final db = ErryDatenbank(NativeDatabase.memory());
  late ErryDaten daten;

  Future<void> oeffnen() async =>
      daten = await ErryDaten.oeffnen(db, uhr: uhr, namensVorschlag: name);

  Future<void> absturz() => oeffnen();

  /// Gesamter Stand zum Vergleichen: Feldspeicher und Lese-Tabellen.
  Future<String> fingerabdruck() async {
    final f = await db
        .customSelect(
          'SELECT tabelle, eintrag, feld, wert, hlc FROM felder '
          'ORDER BY tabelle, eintrag, feld',
        )
        .get();
    final a = await db
        .customSelect(
          'SELECT id, titel, erledigt_am, geloescht_am FROM aufgaben ORDER BY id',
        )
        .get();
    final p = await db
        .customSelect('SELECT id, name, geloescht_am FROM projekte ORDER BY id')
        .get();
    return [
      for (final z in f) z.data.values.join('|'),
      for (final z in a) z.data.values.join('|'),
      for (final z in p) z.data.values.join('|'),
    ].join('\n');
  }
}

/// Ablage, die nach dem Schreiben abstürzt (Bündel ist oben, aber das Gerät
/// hat es nicht mehr vermerkt).
class AbsturzNachSchreiben extends SpeicherAblage {
  bool abstuerzen = false;

  @override
  Future<void> buendelSchreiben(
    String geraet,
    int nummer,
    String inhalt,
  ) async {
    await super.buendelSchreiben(geraet, nummer, inhalt);
    if (abstuerzen) throw StateError('Absturz nach dem Schreiben');
  }
}

void main() {
  var zeit = DateTime(2026, 12, 1, 9);
  DateTime uhr() => zeit;

  test('zwei Geräte: anlegen, abholen, ändern, zurück', () async {
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();

    final uni = await mac.daten.neuerBereich('Uni');
    final p = await mac.daten.neuesProjekt(uni.id, 'Entwerfen 3');
    final a = await mac.daten.neueAufgabe(p.id, 'Grundriss');
    await mac.daten.sync.starten(ablage);
    await pc.daten.sync.starten(ablage);

    expect((await pc.daten.projekte().first).single.name, 'Entwerfen 3');
    zeit = zeit.add(const Duration(minutes: 1));
    await pc.daten.speichernAufgabe(
      a.kopie(titel: 'Grundriss M 1:50', erledigtAm: zeit),
    );
    await pc.daten.sync.abgleichen(ablage);
    await mac.daten.sync.abgleichen(ablage);
    final zurueck = (await mac.daten.aufgaben(p.id).first).single;
    expect(zurueck.titel, 'Grundriss M 1:50');
    expect(zurueck.erledigt, isTrue);
    expect(await mac.fingerabdruck(), await pc.fingerabdruck());
  });

  test('offline geändert und App geschlossen: nichts geht verloren', () async {
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();
    final b = await mac.daten.neuerBereich('Uni');

    ablage.ausfall = () => true; // offline
    await expectLater(
      mac.daten.sync.abgleichen(ablage),
      throwsA(isA<AblageNichtErreichbar>()),
    );
    expect(await mac.daten.sync.wartend(), greaterThan(0));
    await mac.absturz(); // App zu
    ablage.ausfall = () => false; // wieder online
    await mac.daten.sync.abgleichen(ablage);
    await pc.daten.sync.abgleichen(ablage);
    expect((await pc.daten.bereiche().first).single.id, b.id);
  });

  test(
    'Absturz direkt nach dem Hochladen: kein Datenverlust, kein Chaos',
    () async {
      final ablage = AbsturzNachSchreiben();
      final mac = TestGeraet('mac', uhr);
      final pc = TestGeraet('pc', uhr);
      await mac.oeffnen();
      await pc.oeffnen();
      await mac.daten.neuerBereich('Uni');
      ablage.abstuerzen = true;
      await expectLater(mac.daten.sync.hochladen(ablage), throwsStateError);
      await mac.absturz();
      ablage.abstuerzen = false;
      await mac.daten.neuerBereich('Leben');
      await mac.daten.sync.abgleichen(ablage); // lädt doppelt, schadet nicht
      await pc.daten.sync.abgleichen(ablage);
      expect((await pc.daten.bereiche().first).map((x) => x.name), [
        'Uni',
        'Leben',
      ]);
      expect(ablage.buendel[mac.daten.sync.geraet]!.length, 2);
    },
  );

  test('Konfliktkopie: dieselbe Text-Seite offline auf zwei Geräten', () async {
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();
    await mac.daten.sync.dokumentSpeichern('seite', 's1', 'Lobby 120 m²');
    await mac.daten.sync.abgleichen(ablage);
    await pc.daten.sync.abgleichen(ablage);
    zeit = zeit.add(const Duration(minutes: 5));
    await mac.daten.sync.dokumentSpeichern('seite', 's1', 'Lobby, Bar 40 m²');
    zeit = zeit.add(const Duration(minutes: 1));
    await pc.daten.sync.dokumentSpeichern('seite', 's1', 'Lobby 130 m²');
    for (var i = 0; i < 2; i++) {
      await mac.daten.sync.abgleichen(ablage);
      await pc.daten.sync.abgleichen(ablage);
    }
    for (final g in [mac, pc]) {
      expect(await g.daten.sync.dokument('seite', 's1'), 'Lobby 130 m²');
      expect(await g.daten.sync.konfliktkopien('seite', 's1'), [
        'Lobby, Bar 40 m²',
      ]);
    }
  });

  test('Text-Seite: Änderung kommt an, während der Editor offen ist – '
      'nichts wird still überschrieben', () async {
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();
    TextDokument doc(String t) =>
        TextDokument([TextBlock(id: 'b', art: BlockArt.absatz, text: t)]);
    var basis = await mac.daten.textSpeichern('s1', doc('A'), basis: null);
    await mac.daten.sync.abgleichen(ablage);
    await pc.daten.sync.abgleichen(ablage);

    // Der Mac hat die Seite offen (Basis = A). Der PC ändert, der Mac
    // bekommt das per Sync, tippt aber im offenen Editor weiter.
    final pcStand = (await pc.daten.textLesen('s1'))!;
    zeit = zeit.add(const Duration(minutes: 1));
    await pc.daten.textSpeichern('s1', doc('A vom PC'), basis: pcStand.fassung);
    await pc.daten.sync.abgleichen(ablage);
    await mac.daten.sync.abgleichen(ablage);
    zeit = zeit.add(const Duration(minutes: 1));
    basis = await mac.daten.textSpeichern('s1', doc('A vom Mac'), basis: basis);

    final stand = (await mac.daten.textLesen('s1'))!;
    expect(stand.dokument.klartext, 'A vom Mac');
    expect(stand.fassung, basis);
    expect(stand.konflikte.single.klartext, 'A vom PC');
  });

  test('3 Geräte, zufällige Änderungen, Ausfälle und Abstürze – '
      'am Ende überall derselbe Stand; ein neues Gerät startet aus dem '
      'Gesamtstand, auch nach dem Aufräumen', () async {
    for (final seed in [1, 2, 3]) {
      final rnd = Random(seed);
      final ablage = SpeicherAblage()..ausfall = () => rnd.nextInt(5) == 0;
      var echt = DateTime(2026, 12, 1, 9);
      // Jede Geräte-Uhr geht anders falsch.
      final versatz = [for (var i = 0; i < 3; i++) rnd.nextInt(7200) - 3600];
      final geraete = [
        for (var i = 0; i < 3; i++)
          TestGeraet(
            ['mac', 'pc', 'iphone'][i],
            () => echt.add(Duration(seconds: versatz[i])),
          ),
      ];
      for (final g in geraete) {
        await g.oeffnen();
      }
      final b = await geraete[0].daten.neuerBereich('Uni');

      Future<void> versuchen(Future<void> Function() f) async {
        try {
          await f();
        } on AblageNichtErreichbar {
          // offline – später nochmal
        }
      }

      for (var i = 0; i < 1500; i++) {
        echt = echt.add(Duration(seconds: rnd.nextInt(120)));
        final g = geraete[rnd.nextInt(3)];
        final d = g.daten;
        final projekte = await d.projekte().first;
        switch (rnd.nextInt(12)) {
          case 0 || 1:
            await d.neuesProjekt(b.id, 'Projekt $i', farbe: rnd.nextInt(8));
          case 2 || 3 || 4:
            if (projekte.isNotEmpty) {
              final p = projekte[rnd.nextInt(projekte.length)];
              final aufg = await d.aufgaben(p.id).first;
              await d.neueAufgabe(
                p.id,
                'Aufgabe $i',
                elternId: aufg.isNotEmpty && rnd.nextBool()
                    ? aufg[rnd.nextInt(aufg.length)].id
                    : null,
              );
            }
          case 5 || 6 || 7:
            if (projekte.isNotEmpty) {
              final p = projekte[rnd.nextInt(projekte.length)];
              final aufg = await d.aufgaben(p.id).first;
              if (aufg.isNotEmpty) {
                final a = aufg[rnd.nextInt(aufg.length)];
                await d.speichernAufgabe(
                  rnd.nextBool()
                      ? a.kopie(titel: 'Titel $i')
                      : (a.erledigt
                            ? a.kopie(erledigtEntfernen: true)
                            : a.kopie(erledigtAm: echt)),
                );
              }
            }
          case 8:
            if (projekte.isNotEmpty) {
              final p = projekte[rnd.nextInt(projekte.length)];
              final aufg = await d.aufgaben(p.id).first;
              if (aufg.isNotEmpty) {
                await d.aufgabeInPapierkorb(aufg[rnd.nextInt(aufg.length)].id);
              }
            }
          case 9:
            if (projekte.length > 2) {
              await d.projektInPapierkorb(
                projekte[rnd.nextInt(projekte.length)].id,
              );
            }
          case 10:
            await g.absturz();
          default:
            await versuchen(() => d.sync.abgleichen(ablage).then((_) {}));
        }
        if (rnd.nextInt(150) == 0) {
          await versuchen(() => d.sync.standSchreiben(ablage));
          await versuchen(() => d.sync.aufraeumen(ablage).then((_) {}));
        }
      }

      // Alle wieder online, mehrfach rundum abgleichen.
      ablage.ausfall = () => false;
      for (var r = 0; r < 3; r++) {
        for (final g in geraete) {
          await g.daten.sync.abgleichen(ablage);
        }
      }
      final f = await geraete.first.fingerabdruck();
      expect(f, isNotEmpty);
      for (final g in geraete.skip(1)) {
        expect(
          await g.fingerabdruck(),
          f,
          reason: 'Durchlauf $seed, ${g.name}',
        );
      }

      // Stände schreiben, aufräumen, dann kommt ein neues Gerät dazu.
      for (final g in geraete) {
        await g.daten.sync.standSchreiben(ablage);
      }
      final weg = await geraete.first.daten.sync.aufraeumen(ablage);
      expect(weg, greaterThan(0), reason: 'Aufräumen hat nichts entfernt');
      final neu = TestGeraet('ipad', () => echt);
      await neu.oeffnen();
      await neu.daten.sync.starten(ablage);
      expect(await neu.fingerabdruck(), f, reason: 'neues Gerät, $seed');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
