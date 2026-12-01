import 'package:drift/native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

void main() {
  late ErryDatenbank db;
  late ErryDaten daten;
  var jetzt = DateTime(2026, 12, 1, 9);

  setUp(() async {
    db = ErryDatenbank(NativeDatabase.memory());
    daten = await ErryDaten.oeffnen(db, uhr: () => jetzt);
  });
  tearDown(() => db.close());

  test(
    'Bereiche, Projekte und Seiten anlegen und in Reihenfolge lesen',
    () async {
      final uni = await daten.neuerBereich('Uni');
      await daten.neuerBereich('Leben');
      final e3 = await daten.neuesProjekt(uni.id, 'Entwerfen 3', farbe: 0);
      await daten.neuesProjekt(uni.id, 'Baukonstruktion', farbe: 2);
      await daten.neueSeite(e3.id, SeitenArt.board, 'Moodboard');
      await daten.neueSeite(e3.id, SeitenArt.text, 'Recherche');

      expect((await daten.bereiche().first).map((b) => b.name), [
        'Uni',
        'Leben',
      ]);
      expect(
        (await daten.projekte(bereichId: uni.id).first).map((p) => p.name),
        ['Entwerfen 3', 'Baukonstruktion'],
      );
      final seiten = await daten.seiten(e3.id).first;
      expect(seiten.map((s) => s.titel), ['Moodboard', 'Recherche']);
      expect(seiten.first.art, SeitenArt.board);
    },
  );

  test('Umsortieren ändert nur ein Element', () async {
    final uni = await daten.neuerBereich('Uni');
    final a = await daten.neuesProjekt(uni.id, 'A');
    final b = await daten.neuesProjekt(uni.id, 'B');
    final c = await daten.neuesProjekt(uni.id, 'C');
    // C zwischen A und B schieben.
    await daten.speichernProjekt(
      c.kopie(reihenfolge: zwischen(a.reihenfolge, b.reihenfolge)),
    );
    expect((await daten.projekte().first).map((p) => p.name), ['A', 'C', 'B']);
  });

  test(
    'Aufgaben mit Unteraufgaben, Fortschritt, Daten bleiben erhalten',
    () async {
      final uni = await daten.neuerBereich('Uni');
      final p = await daten.neuesProjekt(uni.id, 'Entwerfen 3');
      final grundriss = await daten.neueAufgabe(p.id, 'Grundriss');
      final skizze = await daten.neueAufgabe(
        p.id,
        'Skizze',
        elternId: grundriss.id,
      );
      await daten.neueAufgabe(p.id, 'Reinzeichnen', elternId: grundriss.id);
      await daten.neueAufgabe(p.id, 'Collage');
      await daten.speichernAufgabe(
        skizze.kopie(
          erledigtAm: jetzt,
          faelligAm: DateTime(2026, 12, 5),
          notiz: 'M 1:50',
        ),
      );

      final alle = await daten.aufgaben(p.id).first;
      final baum = AufgabenBaum(alle);
      expect(baum.projekt, const Fortschritt(0, 2));
      expect(baum.aufgabe(grundriss.id), const Fortschritt(1, 2));
      final s = alle.firstWhere((a) => a.id == skizze.id);
      expect(s.notiz, 'M 1:50');
      expect(s.faelligAm, DateTime(2026, 12, 5));
      expect(s.erledigt, isTrue);
    },
  );

  test('Papierkorb: Aufgabe mit Unteraufgaben, wiederherstellen', () async {
    final uni = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(uni.id, 'P');
    final a = await daten.neueAufgabe(p.id, 'A');
    await daten.neueAufgabe(p.id, 'A1', elternId: a.id);
    await daten.neueAufgabe(p.id, 'B');

    await daten.aufgabeInPapierkorb(a.id);
    expect((await daten.aufgaben(p.id).first).map((x) => x.titel), ['B']);
    final korb = await daten.papierkorb();
    expect(
      korb.whereType<Aufgabe>().map((x) => x.titel),
      containsAll(['A', 'A1']),
    );

    await daten.aufgabeWiederherstellen(a.id);
    expect((await daten.aufgaben(p.id).first).map((x) => x.titel).toSet(), {
      'A',
      'A1',
      'B',
    });
  });

  test(
    'Papierkorb: Projekt mit Inhalt; früher einzeln Gelöschtes bleibt gelöscht',
    () async {
      final uni = await daten.neuerBereich('Uni');
      final p = await daten.neuesProjekt(uni.id, 'P');
      await daten.neueSeite(p.id, SeitenArt.text, 'Notizen');
      final alt = await daten.neueAufgabe(p.id, 'schon vorher gelöscht');
      await daten.neueAufgabe(p.id, 'bleibt');

      jetzt = DateTime(2026, 12, 1, 9);
      await daten.aufgabeInPapierkorb(alt.id);
      jetzt = DateTime(2026, 12, 2, 9);
      await daten.projektInPapierkorb(p.id);
      expect(await daten.projekte().first, isEmpty);
      // Im Papierkorb erscheint das Projekt, nicht jede einzelne Aufgabe darin.
      expect((await daten.papierkorb()).whereType<Projekt>(), hasLength(1));

      await daten.projektWiederherstellen(p.id);
      expect((await daten.projekte().first).map((x) => x.name), ['P']);
      expect((await daten.seiten(p.id).first).map((x) => x.titel), ['Notizen']);
      expect((await daten.aufgaben(p.id).first).map((x) => x.titel), [
        'bleibt',
      ]);
    },
  );

  test('Papierkorb zeigt nur 30 Tage, gelöscht wird trotzdem nichts', () async {
    final uni = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(uni.id, 'Alt');
    jetzt = DateTime(2026, 10, 1);
    await daten.projektInPapierkorb(p.id);
    jetzt = DateTime(2026, 12, 1);
    expect(await daten.papierkorb(), isEmpty);
    final zeilen = await db.select(db.projekte).get();
    expect(zeilen.single.name, 'Alt'); // noch da
  });

  test('Kalender-Regeln mit Stichwortliste', () async {
    await daten.speichernRegel(
      const KalenderRegel(
        id: 'r1',
        projektId: 'p',
        kalender: 'Privat',
        stichworte: ['Möbel', 'Entwurf'],
      ),
    );
    final r = (await daten.kalenderRegeln().first).single;
    expect(r.stichworte, ['Möbel', 'Entwurf']);
    expect(r.passt('Grundlagen Möbelentwurf', 'Privat'), isTrue);
  });

  test('Termine spiegeln: nur Geändertes, Entfallenes markiert, '
      'Zuordnung von Hand vor Regel', () async {
    final von = DateTime(2026, 12, 1);
    final bis = DateTime(2026, 12, 29);
    Termin t(String id, String titel, int tag, {String kalender = 'Uni'}) =>
        Termin(
          id: id,
          titel: titel,
          start: DateTime(2026, 12, tag, 10),
          ende: DateTime(2026, 12, tag, 12),
          kalender: kalender,
        );
    final erst = [t('a', 'Korrektur Entwerfen', 2), t('b', 'Gym', 3)];
    expect(await daten.termineSpiegeln(erst, von: von, bis: bis), 2);
    expect(await daten.termineSpiegeln(erst, von: von, bis: bis), 0);
    final ausgang = await daten.sync.wartend();

    // „Gym“ entfällt, „Korrektur“ wird verschoben.
    expect(
      await daten.termineSpiegeln(
        [t('a', 'Korrektur Entwerfen', 4)],
        von: von,
        bis: bis,
      ),
      2,
    );
    expect(await daten.sync.wartend(), greaterThan(ausgang));
    final sichtbar = await daten.termine(von: von, bis: bis).first;
    expect(sichtbar.map((x) => x.id), ['a']);
    expect(sichtbar.single.start, DateTime(2026, 12, 4, 10));

    final uni = await daten.neuerBereich('Uni');
    final e3 = await daten.neuesProjekt(uni.id, 'Entwerfen 3');
    final gym = await daten.neuesProjekt(uni.id, 'Gym');
    await daten.neueRegel(e3.id, stichworte: ['korrektur']);
    var regeln = await daten.kalenderRegeln().first;
    expect(projektFuerTermin(sichtbar.single, regeln), e3.id);

    await daten.terminZuordnen('a', gym.id);
    regeln = await daten.kalenderRegeln().first;
    expect(projektFuerTermin(sichtbar.single, regeln), gym.id);

    await daten.terminZuordnen('a', null);
    regeln = await daten.kalenderRegeln().first;
    expect(projektFuerTermin(sichtbar.single, regeln), e3.id);
  });
}
