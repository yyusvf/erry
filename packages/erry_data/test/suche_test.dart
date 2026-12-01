import 'package:drift/native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

import 'sync_test.dart' show TestGeraet;

TextDokument text(String t) =>
    TextDokument([TextBlock(id: 'b', art: BlockArt.absatz, text: t)]);

void main() {
  late ErryDatenbank db;
  late ErryDaten daten;

  setUp(() async {
    db = ErryDatenbank(NativeDatabase.memory());
    daten = await ErryDaten.oeffnen(db);
  });
  tearDown(() => db.close());

  test('findet Projekte, Seiten-Texte und Aufgaben, ohne Akzente, '
      'auch Wortanfänge', () async {
    final b = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(b.id, 'Möbelentwurf');
    final s = await daten.neueSeite(p.id, SeitenArt.text, 'Vorlesung 3');
    await daten.textSpeichern(
      s.id,
      text('Innendämmung braucht einen guten Tauwasserschutz.'),
      basis: null,
    );
    await daten.neueAufgabe(p.id, 'Tauwasser-Nachweis rechnen');

    final m = await daten.suchen('mobel');
    expect(m.single.art, TrefferArt.projekt);

    final t = await daten.suchen('tauwasser');
    expect(
      t.map((x) => x.art),
      containsAll([TrefferArt.seite, TrefferArt.aufgabe]),
    );
    final seite = t.firstWhere((x) => x.art == TrefferArt.seite);
    expect(seite.id, s.id);
    expect(seite.projektId, p.id);
    expect(seite.ausschnitt, contains('${Treffer.markeAn}Tauwasserschutz'));

    // Mehrere Wörter: alle müssen vorkommen.
    expect(await daten.suchen('innendämmung guten'), hasLength(1));
    expect(await daten.suchen('innendämmung gym'), isEmpty);
    expect(await daten.suchen('  '), isEmpty);
    expect(
      await daten.suchen('"tau*'),
      isNotEmpty,
    ); // Sonderzeichen stören nicht
  });

  test('Änderungen und Papierkorb halten den Index aktuell', () async {
    final b = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(b.id, 'Entwerfen');
    final s = await daten.neueSeite(p.id, SeitenArt.text, 'Notizen');
    var basis = await daten.textSpeichern(s.id, text('Lobby'), basis: null);
    expect(await daten.suchen('lobby'), hasLength(1));
    basis = await daten.textSpeichern(s.id, text('Foyer'), basis: basis);
    expect(await daten.suchen('lobby'), isEmpty);
    expect(await daten.suchen('foyer'), hasLength(1));

    await daten.speichernSeite(s.kopie(titel: 'Recherche Hotel'));
    expect((await daten.suchen('hotel')).single.titel, 'Recherche Hotel');

    await daten.projektInPapierkorb(p.id);
    expect(await daten.suchen('foyer'), isEmpty);
    expect(await daten.suchen('entwerfen'), isEmpty);
    await daten.projektWiederherstellen(p.id);
    expect(await daten.suchen('foyer'), hasLength(1));
  });

  test('Was per Sync ankommt, ist sofort suchbar', () async {
    var zeit = DateTime(2026, 12, 1, 9);
    DateTime uhr() => zeit = zeit.add(const Duration(seconds: 1));
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();
    final b = await mac.daten.neuerBereich('Uni');
    final p = await mac.daten.neuesProjekt(b.id, 'Entwerfen');
    final s = await mac.daten.neueSeite(p.id, SeitenArt.text, 'Notizen');
    await mac.daten.textSpeichern(s.id, text('Terrazzo hell'), basis: null);
    await mac.daten.sync.abgleichen(ablage);
    await pc.daten.sync.abgleichen(ablage);
    expect((await pc.daten.suchen('terrazzo')).single.id, s.id);
  });

  test('Schnell: ein Wort aus 2000 Mitschriften in unter 0,5 s', () async {
    final b = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(b.id, 'Archiv');
    final fuell =
        'Wand Decke Boden Fenster Tür Treppe Licht Farbe Material Raum ' * 30;
    await db.transaction(() async {
      for (var i = 0; i < 2000; i++) {
        final s = await daten.neueSeite(p.id, SeitenArt.text, 'Mitschrift $i');
        await daten.textSpeichern(
          s.id,
          text(i == 1234 ? '$fuell Kalziumsilikat' : fuell),
          basis: null,
        );
      }
    });
    final uhr = Stopwatch()..start();
    final t = await daten.suchen('kalziumsil');
    uhr.stop();
    expect(t.single.titel, 'Mitschrift 1234');
    expect(uhr.elapsedMilliseconds, lessThan(500));
    // ignore: avoid_print
    print('Suche in 2000 Seiten: ${uhr.elapsedMilliseconds} ms');
  });
}
