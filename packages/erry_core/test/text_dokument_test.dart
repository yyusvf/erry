import 'package:erry_core/erry_core.dart';
import 'package:test/test.dart';

void main() {
  test('Text-Dokument hin und zurück', () {
    const d = TextDokument([
      TextBlock(id: 'a', art: BlockArt.ueberschrift1, text: 'Vorlesung'),
      TextBlock(
        id: 'b',
        art: BlockArt.absatz,
        text: 'Mehr auf erry.de',
        marken: [
          Marke(MarkenArt.fett, 0, 4),
          Marke(MarkenArt.link, 8, 16, url: 'https://erry.de'),
        ],
      ),
      TextBlock(id: 'c', art: BlockArt.punkt, text: 'Sockel', einzug: 1),
      TextBlock(
        id: 'd',
        art: BlockArt.checkbox,
        text: 'Skizze',
        erledigt: true,
        aufgabeId: 'x',
      ),
    ]);
    final wieder = TextDokument.lesen(d.kodieren());
    expect(wieder, d);
    expect(wieder.bloecke[1].marken[1].url, 'https://erry.de');
    expect(wieder.bloecke[3].aufgabeId, 'x');
    expect(d.klartext, 'Vorlesung\nMehr auf erry.de\nSockel\nSkizze');
  });

  test('Unbekannte Block-Art wird zum Absatz', () {
    final d = TextDokument.lesen(
      '{"v":2,"bloecke":[{"id":"a","art":"tabelle","text":"x"}]}',
    );
    expect(d.bloecke.single.art, BlockArt.absatz);
    expect(d.bloecke.single.text, 'x');
  });

  test('Markdown für die lesbare Sicherung', () {
    const d = TextDokument([
      TextBlock(id: 'a', art: BlockArt.ueberschrift1, text: 'Vorlesung'),
      TextBlock(
        id: 'b',
        art: BlockArt.absatz,
        text: 'Mehr auf erry.de',
        marken: [
          Marke(MarkenArt.fett, 0, 4),
          Marke(MarkenArt.link, 9, 16, url: 'https://erry.de'),
        ],
      ),
      TextBlock(id: 'c', art: BlockArt.punkt, text: 'Sockel', einzug: 1),
      TextBlock(id: 'd', art: BlockArt.nummer, text: 'Eins'),
      TextBlock(id: 'e', art: BlockArt.nummer, text: 'Zwei'),
      TextBlock(
        id: 'f',
        art: BlockArt.checkbox,
        text: 'Skizze',
        erledigt: true,
      ),
    ]);
    expect(
      d.markdown,
      '# Vorlesung\n'
      '**Mehr** auf [erry.de](https://erry.de)\n'
      '  - Sockel\n'
      '1. Eins\n'
      '2. Zwei\n'
      '- [x] Skizze',
    );
  });
}
