import 'dart:math';

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

import 'sync_test.dart' show TestGeraet;

void main() {
  var zeit = DateTime(2026, 12, 2, 9);
  DateTime uhr() => zeit = zeit.add(const Duration(milliseconds: 700));

  BoardElement notiz(String id, String reihenfolge) => BoardElement(
    id: id,
    seiteId: 's1',
    art: ElementArt.notiz,
    x: 0,
    y: 0,
    breite: 200,
    hoehe: 120,
    reihenfolge: reihenfolge,
    inhalt: 'Notiz $id',
    stil: const {'fuellung': '#F2E3B3'},
  );

  test('Anlegen, ändern, löschen und alles rückgängig machen', () async {
    final g = TestGeraet('mac', uhr);
    await g.oeffnen();
    final d = g.daten;
    final v = Verlauf();
    Future<void> tun(BoardOperation op) async {
      await d.boardAnwenden(op);
      v.merken(op);
    }

    final e = notiz('e1', await d.elementReihenfolgeOben('s1'));
    await tun(BoardOperation.anlegen([e], jetzt: uhr()));
    var liste = await d.elemente('s1').first;
    expect(liste.single.inhalt, 'Notiz e1');

    await tun(BoardOperation.aendern('Verschieben', liste, (_) => {'x': 50.0}));
    liste = await d.elemente('s1').first;
    await tun(
      BoardOperation.aendern('Farbe', liste, (_) => {'s.fuellung': '#B3D4F2'}),
    );
    liste = await d.elemente('s1').first;
    expect(liste.single.x, 50);
    expect(liste.single.stil['fuellung'], '#B3D4F2');

    await tun(BoardOperation.loeschen(liste, jetzt: uhr()));
    expect(await d.elemente('s1').first, isEmpty);

    // Alles zurück: Löschen, Farbe, Verschieben, Anlegen.
    await d.boardAnwenden(v.zurueck()!);
    expect((await d.elemente('s1').first).single.stil['fuellung'], '#B3D4F2');
    await d.boardAnwenden(v.zurueck()!);
    expect((await d.elemente('s1').first).single.stil['fuellung'], '#F2E3B3');
    await d.boardAnwenden(v.zurueck()!);
    expect((await d.elemente('s1').first).single.x, 0);
    await d.boardAnwenden(v.zurueck()!);
    expect(await d.elemente('s1').first, isEmpty);
    // Und wieder vor.
    await d.boardAnwenden(v.vor()!);
    expect((await d.elemente('s1').first).single.inhalt, 'Notiz e1');
  });

  test(
    'Zwei Geräte gleichzeitig: Mac verschiebt, PC färbt – beides bleibt',
    () async {
      final ablage = SpeicherAblage();
      final mac = TestGeraet('mac', uhr);
      final pc = TestGeraet('pc', uhr);
      await mac.oeffnen();
      await pc.oeffnen();
      await mac.daten.boardAnwenden(
        BoardOperation.anlegen([notiz('e1', 'a')], jetzt: uhr()),
      );
      await mac.daten.sync.abgleichen(ablage);
      await pc.daten.sync.abgleichen(ablage);
      final aufMac = await mac.daten.elemente('s1').first;
      final aufPc = await pc.daten.elemente('s1').first;
      // Beide offline bearbeiten.
      await mac.daten.boardAnwenden(
        BoardOperation.aendern(
          'Verschieben',
          aufMac,
          (_) => {'x': 300.0, 'y': 40.0},
        ),
      );
      await pc.daten.boardAnwenden(
        BoardOperation.aendern(
          'Farbe',
          aufPc,
          (_) => {'s.fuellung': '#C9E4CA'},
        ),
      );
      for (var i = 0; i < 2; i++) {
        await mac.daten.sync.abgleichen(ablage);
        await pc.daten.sync.abgleichen(ablage);
      }
      for (final g in [mac, pc]) {
        final e = (await g.daten.elemente('s1').first).single;
        expect(e.x, 300);
        expect(e.y, 40);
        expect(e.stil['fuellung'], '#C9E4CA');
      }
    },
  );

  test('3 Geräte, zufällige Board-Operationen offline – am Ende überall '
      'dasselbe Board', () async {
    for (final seed in [1, 2, 3]) {
      final rnd = Random(seed);
      final ablage = SpeicherAblage();
      final geraete = [
        for (final n in ['mac', 'pc', 'iphone']) TestGeraet('$n$seed', uhr),
      ];
      for (final g in geraete) {
        await g.oeffnen();
      }
      for (var runde = 0; runde < 60; runde++) {
        final g = geraete[rnd.nextInt(3)];
        final da = await g.daten.elemente('s1').first;
        final BoardOperation op;
        if (da.isEmpty || rnd.nextInt(5) == 0) {
          op = BoardOperation.anlegen([
            notiz(
              '${g.name}-$runde',
              await g.daten.elementReihenfolgeOben('s1'),
            ),
          ], jetzt: uhr());
        } else {
          final e = da[rnd.nextInt(da.length)];
          op = switch (rnd.nextInt(4)) {
            0 => BoardOperation.loeschen([e], jetzt: uhr()),
            1 => BoardOperation.aendern(
              'Farbe',
              [e],
              (_) => {
                's.fuellung': '#${rnd.nextInt(0xFFFFFF).toRadixString(16)}',
              },
            ),
            2 => BoardOperation.aendern('Text', [
              e,
            ], (_) => {'inhalt': 'Text $runde'}),
            _ => BoardOperation.aendern(
              'Verschieben',
              [e],
              (x) => {'x': x.x + rnd.nextInt(100), 'y': x.y - rnd.nextInt(50)},
            ),
          };
        }
        await g.daten.boardAnwenden(op);
        // Ab und zu gleicht ein Gerät ab.
        if (rnd.nextInt(3) == 0) {
          await geraete[rnd.nextInt(3)].daten.sync.abgleichen(ablage);
        }
      }
      for (var i = 0; i < 2; i++) {
        for (final g in geraete) {
          await g.daten.sync.abgleichen(ablage);
        }
      }
      String bild(List<BoardElement> l) =>
          l.map((e) => '${e.id}|${e.felder}').join('\n');
      final erstes = bild(await geraete.first.daten.elemente('s1').first);
      expect(erstes, isNotEmpty);
      for (final g in geraete.skip(1)) {
        expect(bild(await g.daten.elemente('s1').first), erstes);
      }
    }
  });

  test('Standards: App, Projekt darüber, ersetzen und auf dem anderen '
      'Gerät', () async {
    final ablage = SpeicherAblage();
    final mac = TestGeraet('mac', uhr);
    final pc = TestGeraet('pc', uhr);
    await mac.oeffnen();
    await pc.oeffnen();
    final d = mac.daten;
    await d.standardSetzen(
      const BoardStandard(
        art: ElementArt.text,
        stil: {'ausrichtung': 'mitte', 'schriftGroesse': 20},
      ),
    );
    await d.standardSetzen(
      const BoardStandard(
        art: ElementArt.text,
        projektId: 'p1',
        stil: {'schriftGroesse': 24},
      ),
    );
    expect(await d.standardStil(ElementArt.text, null), {
      'ausrichtung': 'mitte',
      'schriftGroesse': 20,
    });
    expect(await d.standardStil(ElementArt.text, 'p1'), {
      'ausrichtung': 'mitte',
      'schriftGroesse': 24,
    });
    expect(await d.standardStil(ElementArt.notiz, 'p1'), isEmpty);

    // Neu festlegen ersetzt: die Ausrichtung fällt weg.
    await d.standardSetzen(
      const BoardStandard(art: ElementArt.text, stil: {'gewicht': 600}),
    );
    expect(await d.standardStil(ElementArt.text, null), {'gewicht': 600});

    await mac.daten.sync.abgleichen(ablage);
    await pc.daten.sync.abgleichen(ablage);
    expect(await pc.daten.standardStil(ElementArt.text, 'p1'), {
      'gewicht': 600,
      'schriftGroesse': 24,
    });
    expect(await pc.daten.standards().first, hasLength(2));
  });

  test(
    'Freihand: Punktliste im Stil bleibt erhalten (PHASE-4.md, 8)',
    () async {
      final g = TestGeraet('mac', uhr);
      await g.oeffnen();
      final d = g.daten;
      const e = BoardElement(
        id: 'f1',
        seiteId: 's1',
        art: ElementArt.freihand,
        x: 10,
        y: 10,
        breite: 50,
        hoehe: 20,
        reihenfolge: 'a',
        stil: {
          'punkte': [0.0, 0.5, 0.25, 1.0, 1.0, 0.0],
        },
      );
      await d.boardAnwenden(BoardOperation.anlegen([e], jetzt: uhr()));
      final zurueck = (await d.elemente('s1').first).single;
      expect(zurueck.art, ElementArt.freihand);
      expect(zurueck.stil['punkte'], [0.0, 0.5, 0.25, 1.0, 1.0, 0.0]);
    },
  );
}
