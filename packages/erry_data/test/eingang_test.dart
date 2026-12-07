import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

/// Eingang (PHASE-3.md, Schritt 3).
void main() {
  Future<ErryDaten> geraet(String name) => ErryDaten.oeffnen(
    ErryDatenbank(NativeDatabase.memory()),
    namensVorschlag: name,
  );

  test('Hinzufügen, einsortieren mit Rückgängig, Papierkorb', () async {
    final d = await geraet('mac');
    final datei = await d.dateiAblegen(Uint8List.fromList([1, 2, 3]), 'dwg');
    final a = await d.eingangHinzufuegen(
      art: EingangArt.datei,
      inhalt: 'Plan.dwg',
      datei: datei,
      angaben: {'bytes': 3},
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final b = await d.eingangHinzufuegen(
      art: EingangArt.link,
      inhalt: 'https://example.com',
    );
    var liste = await d.eingang().first;
    expect([for (final e in liste) e.id], [b.id, a.id]);
    expect(liste.last.angaben['bytes'], 3);
    expect(await d.benutzteDateien(), contains(datei));

    await d.eingangAendern(a.id, {'notiz': 'für Entwurf 3'});
    expect((await d.eingang().first).last.notiz, 'für Entwurf 3');

    // Einsortieren als Teil einer Board-Operation; Rückgängig holt es zurück.
    final op = BoardOperation('Einsortieren', [
      ElementAenderung(
        a.id,
        tabelle: EingangEintrag.tabelle,
        vorher: const {'einsortiertAm': null},
        nachher: {'einsortiertAm': DateTime(2026, 12, 7).toIso8601String()},
      ),
    ]);
    await d.boardAnwenden(op);
    liste = await d.eingang().first;
    expect([for (final e in liste) e.id], [b.id]);
    expect(await d.benutzteDateien(), isNot(contains(datei)));
    await d.boardAnwenden(op.umgekehrt);
    expect(await d.eingang().first, hasLength(2));

    await d.eingangInPapierkorb(b.id);
    expect(await d.eingang().first, hasLength(1));
    expect((await d.papierkorb()).whereType<EingangEintrag>().single.id, b.id);
    await d.eingangWiederherstellen(b.id);
    expect(await d.eingang().first, hasLength(2));
  });

  test('Eingang synchronisiert', () async {
    final ablage = SpeicherAblage();
    final mac = await geraet('mac');
    final pc = await geraet('pc');
    final e = await mac.eingangHinzufuegen(
      art: EingangArt.link,
      inhalt: 'https://www.archdaily.com/1',
      angaben: {'titel': 'Haus'},
    );
    await mac.sync.abgleichen(ablage);
    await pc.sync.abgleichen(ablage);
    final dort = (await pc.eingang().first).single;
    expect(dort.id, e.id);
    expect(dort.art, EingangArt.link);
    expect(dort.angaben['titel'], 'Haus');
    expect(dort.erstelltAm, e.erstelltAm);
  });

  test('Dateien in Text-Seiten zählen als benutzt (Schritt 4)', () async {
    final d = await geraet('mac');
    final b = await d.neuerBereich('Uni');
    final p = await d.neuesProjekt(b.id, 'Statik');
    final s = await d.neueSeite(p.id, SeitenArt.text, 'Vorlesung');
    final datei = await d.dateiAblegen(Uint8List.fromList([4, 5]), 'jpg');
    await d.textSpeichern(
      s.id,
      TextDokument([
        TextBlock(id: 'a', art: BlockArt.bild, text: 'Foto.jpg', datei: datei),
      ]),
      basis: null,
    );
    expect(await d.benutzteDateien(), contains(datei));
    await d.seiteInPapierkorb(s.id);
    expect(await d.benutzteDateien(), isNot(contains(datei)));
  });
}
