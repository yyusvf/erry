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

  test('Bilder, Links und Dateien (PHASE-3.md, Schritt 4)', () {
    const d = TextDokument([
      TextBlock(
        id: 'a',
        art: BlockArt.bild,
        text: 'Skizze.jpg',
        datei: 'abc.jpg',
        angaben: {'breite': 800, 'hoehe': 600, 'anteil': 0.5},
      ),
      TextBlock(
        id: 'b',
        art: BlockArt.link,
        text: 'https://erry.de',
        datei: 'def.png',
        angaben: {'titel': 'Erry', 'linkStand': 'fertig'},
      ),
      TextBlock(id: 'c', art: BlockArt.datei, text: 'Plan.pdf', datei: 'g.pdf'),
    ]);
    final wieder = TextDokument.lesen(d.kodieren());
    expect(wieder, d);
    expect(wieder.bloecke.first.anteil, 0.5);
    expect(wieder.bloecke[1].titel, 'Erry');
    expect(wieder.dateien, {'abc.jpg', 'def.png', 'g.pdf'});
    expect(
      d.markdown,
      '![Skizze.jpg](abc.jpg)\n'
      '[Erry](https://erry.de)\n'
      '[Plan.pdf](g.pdf)',
    );
    expect(d.klartext, contains('Erry'));
    // Ältere Apps kennen die Arten nicht und zeigen den Namen als Absatz.
    final alt = TextBlock.ausJson({'id': 'x', 'art': 'video', 'text': 'Film'});
    expect(alt.art, BlockArt.absatz);
    expect(alt.text, 'Film');
  });
}
