import 'dart:convert';

import 'package:drift/native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

void main() {
  var zeit = DateTime(2026, 12, 2, 9);
  DateTime uhr() => zeit = zeit.add(const Duration(seconds: 1));

  Future<ErryDaten> geraet(String name) => ErryDaten.oeffnen(
    ErryDatenbank(NativeDatabase.memory()),
    uhr: uhr,
    namensVorschlag: name,
  );

  test('Sicherung: lesbarer Teil und Wiederherstellen auf leerem Gerät, '
      'ohne Neueres zu überschreiben', () async {
    final mac = await geraet('mac');
    final b = await mac.neuerBereich('Uni');
    final p = await mac.neuesProjekt(b.id, 'Entwerfen 3');
    final g = await mac.neueAufgabe(p.id, 'Grundriss');
    await mac.neueAufgabe(p.id, 'Möblierung', elternId: g.id);
    final s = await mac.neueSeite(p.id, SeitenArt.text, 'Recherche');
    await mac.textSpeichern(
      s.id,
      const TextDokument([
        TextBlock(id: 'a', art: BlockArt.ueberschrift1, text: 'Lobby'),
        TextBlock(id: 'b', art: BlockArt.punkt, text: 'Terrazzo'),
      ]),
      basis: null,
    );

    final json = await mac.sicherung();
    final j = jsonDecode(json) as Map<String, dynamic>;
    final bereich = (j['lesbar'] as List).single as Map<String, dynamic>;
    final projekt = (bereich['projekte'] as List).first as Map<String, dynamic>;
    expect(projekt['name'], 'Entwerfen 3');
    expect(projekt['aufgaben'], '- [ ] Grundriss\n  - [ ] Möblierung');
    final seite = (projekt['seiten'] as List).single as Map<String, dynamic>;
    expect(seite['text'], '# Lobby\n- Terrazzo');

    // Neues Gerät: alles kommt zurück und wird zum Hochladen vorgemerkt.
    final neu = await geraet('neu');
    final n = await neu.sicherungEinspielen(json);
    expect(n, greaterThan(0));
    expect((await neu.projekte().first).single.name, 'Entwerfen 3');
    expect((await neu.aufgaben(p.id).first).length, 2);
    expect((await neu.textLesen(s.id))!.dokument.klartext, 'Lobby\nTerrazzo');
    expect(await neu.suchen('terrazzo'), hasLength(1));
    expect(await neu.sync.wartend(), greaterThan(0));

    // Alte Sicherung auf dem Mac: neuere Umbenennung bleibt.
    await mac.speichernProjekt(p.kopie(name: 'Entwerfen 3 – Hotel'));
    await mac.sicherungEinspielen(json);
    expect((await mac.projekte().first).single.name, 'Entwerfen 3 – Hotel');

    expect(
      () => mac.sicherungEinspielen('{"x":1}'),
      throwsA(isA<FormatException>()),
    );
  });
}
