import 'dart:math';

import 'package:erry_core/erry_core.dart';
import 'package:test/test.dart';

void main() {
  group('IDs', () {
    test('Format, Version 7 und eindeutig', () {
      final ids = {for (var i = 0; i < 10000; i++) neueId()};
      expect(ids, hasLength(10000));
      final id = ids.first;
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
          r'[0-9a-f]{12}$',
        ).hasMatch(id),
        isTrue,
      );
    });

    test('spätere Zeit sortiert später', () {
      final a = neueId(DateTime(2026, 1, 1));
      final b = neueId(DateTime(2026, 1, 2));
      expect(a.compareTo(b), lessThan(0));
    });
  });

  group('Reihenfolge', () {
    test('Anfang, Ende, dazwischen', () {
      final a = zwischen(null, null);
      final b = zwischen(a, null);
      final m = zwischen(a, b);
      final vorne = zwischen(null, a);
      expect([vorne, a, m, b], orderedEquals(([vorne, a, m, b]..sort())));
      expect({vorne, a, m, b}, hasLength(4));
    });

    test('10 000 zufällige Einfügungen bleiben geordnet und eindeutig', () {
      final rnd = Random(7);
      final liste = <String>[];
      for (var i = 0; i < 10000; i++) {
        final pos = liste.isEmpty ? 0 : rnd.nextInt(liste.length + 1);
        final vor = pos == 0 ? null : liste[pos - 1];
        final nach = pos == liste.length ? null : liste[pos];
        liste.insert(pos, zwischen(vor, nach));
      }
      final sortiert = [...liste]..sort();
      expect(liste, orderedEquals(sortiert));
      expect(liste.toSet(), hasLength(liste.length));
      // Schlüssel bleiben kurz genug.
      expect(liste.map((s) => s.length).reduce(max), lessThan(40));
    });

    test('immer wieder vorne einfügen', () {
      var erster = zwischen(null, null);
      for (var i = 0; i < 1000; i++) {
        final neu = zwischen(null, erster);
        expect(neu.compareTo(erster), lessThan(0));
        erster = neu;
      }
    });

    test('falsche Reihenfolge wird abgelehnt', () {
      expect(() => zwischen('b', 'a'), throwsArgumentError);
    });
  });

  group('Aufgaben', () {
    Aufgabe a(String id, {String? eltern, bool erledigt = false}) => Aufgabe(
      id: id,
      projektId: 'p',
      titel: id,
      reihenfolge: id,
      elternId: eltern,
      erledigtAm: erledigt ? DateTime(2026) : null,
    );

    test('Fortschritt von Projekt und Aufgabe, Papierkorb zählt nicht', () {
      final baum = AufgabenBaum([
        a('1', erledigt: true),
        a('2'),
        a('3'),
        a('2a', eltern: '2', erledigt: true),
        a('2b', eltern: '2'),
        a('2c', eltern: '2'),
        a('4').kopie(geloeschtAm: DateTime(2026)),
      ]);
      expect(baum.projekt, const Fortschritt(1, 3));
      expect(baum.aufgabe('2'), const Fortschritt(1, 3));
      expect(baum.aufgabe('1'), const Fortschritt(1, 1));
      expect(baum.kinder('2').map((x) => x.id), ['2a', '2b', '2c']);
    });

    test('überfällig nur vor heute und unerledigt', () {
      final jetzt = DateTime(2026, 12, 1, 9);
      final x = Aufgabe(
        id: 'x',
        projektId: 'p',
        titel: 'x',
        reihenfolge: 'a',
        faelligAm: DateTime(2026, 11, 30),
      );
      expect(x.ueberfaellig(jetzt), isTrue);
      expect(
        x.kopie(faelligAm: DateTime(2026, 12, 1)).ueberfaellig(jetzt),
        isFalse,
      );
      expect(x.kopie(erledigtAm: jetzt).ueberfaellig(jetzt), isFalse);
    });
  });

  test('Papierkorb: 30 Tage sichtbar, danach nur ausgeblendet', () {
    final b = Bereich(
      id: 'b',
      name: 'Uni',
      reihenfolge: 'a',
      geloeschtAm: DateTime(2026, 11, 1),
    );
    expect(b.imPapierkorb, isTrue);
    expect(b.imPapierkorbSichtbar(DateTime(2026, 11, 20)), isTrue);
    expect(b.imPapierkorbSichtbar(DateTime(2026, 12, 5)), isFalse);
  });

  test('Kalender-Regel', () {
    const r = KalenderRegel(
      id: 'r',
      projektId: 'p',
      kalender: 'Privat',
      stichworte: ['möbel'],
    );
    expect(r.passt('Grundlagen Möbelentwurf', 'Privat'), isTrue);
    expect(r.passt('Grundlagen Möbelentwurf', 'Arbeit'), isFalse);
    expect(r.passt('Marketing', 'Privat'), isFalse);
  });

  test('Termin einem Projekt zuordnen: von Hand vor Regel', () {
    final t = Termin(
      id: 'k1@1',
      titel: 'Korrektur Entwerfen',
      start: DateTime(2026, 12, 2, 10),
      ende: DateTime(2026, 12, 2, 12),
      kalender: 'Uni',
    );
    const leer = KalenderRegel(id: 'x', projektId: 'falsch');
    const regel = KalenderRegel(
      id: 'r',
      projektId: 'e3',
      stichworte: ['korrektur'],
    );
    expect(leer.passt(t.titel, t.kalender), isFalse);
    expect(projektFuerTermin(t, [leer, regel]), 'e3');
    expect(
      projektFuerTermin(t, [
        regel,
        const KalenderRegel(id: 'h', projektId: 'gym', terminId: 'k1@1'),
      ]),
      'gym',
    );
    expect(t.amTag(DateTime(2026, 12, 2)), isTrue);
    expect(t.amTag(DateTime(2026, 12, 3)), isFalse);
  });
}
