import 'package:erry/text/umwandeln.dart';
import 'package:erry_core/erry_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_editor/super_editor.dart';

void main() {
  test('Erry-Format ↔ super_editor ohne Verlust', () {
    const d = TextDokument([
      TextBlock(id: 'a', art: BlockArt.ueberschrift1, text: 'Vorlesung'),
      TextBlock(
        id: 'b',
        art: BlockArt.absatz,
        text: 'Hallo Welt, mehr auf erry.de',
        marken: [
          Marke(MarkenArt.fett, 0, 5),
          Marke(MarkenArt.kursiv, 6, 10),
          Marke(MarkenArt.link, 21, 28, url: 'https://erry.de'),
        ],
      ),
      TextBlock(id: 'c', art: BlockArt.punkt, text: 'Sockel', einzug: 1),
      TextBlock(id: 'd', art: BlockArt.nummer, text: 'Eins'),
      TextBlock(
        id: 'e',
        art: BlockArt.checkbox,
        text: 'Skizze',
        erledigt: true,
        aufgabeId: 'x',
      ),
      TextBlock(id: 'f', art: BlockArt.zitat, text: 'Weniger ist mehr'),
      TextBlock(id: 'g', art: BlockArt.trennlinie),
      TextBlock(id: 'h', art: BlockArt.ueberschrift2, text: 'Teil 2'),
    ]);
    final editor = zuEditor(d);
    final b = editor.getNodeById('b')! as ParagraphNode;
    expect(b.text.getAllAttributionsAt(4), contains(boldAttribution));
    expect(b.text.getAllAttributionsAt(5), isNot(contains(boldAttribution)));
    expect(ausEditor(editor).kodieren(), d.kodieren());
  });
}
