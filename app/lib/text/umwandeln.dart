import 'package:erry_core/erry_core.dart';
import 'package:super_editor/super_editor.dart';

import 'medien.dart';

/// Übersetzt zwischen Errys Textformat ([TextDokument]) und dem Dokument
/// von super_editor. Nur diese Datei kennt beide Seiten; wird der Editor
/// einmal getauscht, ist nur sie neu zu schreiben (KONZEPT.md, 7).

/// Schlüssel in den Metadaten eines Blocks für die verbundene Aufgabe.
const aufgabeSchluessel = 'erryAufgabe';

const _blockArtSchluessel = 'blockType';

MutableDocument zuEditor(TextDokument d) =>
    MutableDocument(nodes: [for (final b in d.bloecke) _knoten(b)]);

DocumentNode _knoten(TextBlock b) {
  final text = _attributiert(b.text, b.marken);
  return switch (b.art) {
    BlockArt.absatz => ParagraphNode(id: b.id, text: text),
    BlockArt.ueberschrift1 => ParagraphNode(
      id: b.id,
      text: text,
      metadata: const {_blockArtSchluessel: header1Attribution},
    ),
    BlockArt.ueberschrift2 => ParagraphNode(
      id: b.id,
      text: text,
      metadata: const {_blockArtSchluessel: header2Attribution},
    ),
    BlockArt.ueberschrift3 => ParagraphNode(
      id: b.id,
      text: text,
      metadata: const {_blockArtSchluessel: header3Attribution},
    ),
    BlockArt.zitat => ParagraphNode(
      id: b.id,
      text: text,
      metadata: const {_blockArtSchluessel: blockquoteAttribution},
    ),
    BlockArt.punkt => ListItemNode.unordered(
      id: b.id,
      text: text,
      indent: b.einzug,
    ),
    BlockArt.nummer => ListItemNode.ordered(
      id: b.id,
      text: text,
      indent: b.einzug,
    ),
    BlockArt.checkbox => TaskNode(
      id: b.id,
      text: text,
      isComplete: b.erledigt,
      indent: b.einzug,
      metadata: {aufgabeSchluessel: ?b.aufgabeId},
    ),
    BlockArt.trennlinie => HorizontalRuleNode(id: b.id),
    BlockArt.bild || BlockArt.link || BlockArt.datei => MedienKnoten(b),
  };
}

AttributedText _attributiert(String text, List<Marke> marken) {
  final t = AttributedText(text);
  for (final m in marken) {
    if (m.start >= m.ende || m.ende > text.length) continue;
    final a = switch (m.art) {
      MarkenArt.fett => boldAttribution,
      MarkenArt.kursiv => italicsAttribution,
      MarkenArt.unterstrichen => underlineAttribution,
      MarkenArt.durchgestrichen => strikethroughAttribution,
      MarkenArt.code => codeAttribution,
      MarkenArt.link => LinkAttribution(m.url ?? ''),
    };
    t.addAttribution(a, SpanRange(m.start, m.ende - 1));
  }
  return t;
}

TextDokument ausEditor(Document d) =>
    TextDokument([for (final n in d) ?_block(n)]);

TextBlock? _block(DocumentNode n) {
  if (n is HorizontalRuleNode) {
    return TextBlock(id: n.id, art: BlockArt.trennlinie);
  }
  if (n is MedienKnoten) return n.block;
  if (n is ImageNode) {
    // Bilder kennt Errys Format noch nicht: als Link-Text behalten statt
    // still zu verlieren.
    return TextBlock(id: n.id, art: BlockArt.absatz, text: n.imageUrl);
  }
  if (n is! TextNode) {
    return TextBlock(id: n.id, art: BlockArt.absatz); // nichts verlieren
  }
  final text = n.text.toPlainText();
  final marken = _marken(n.text);
  if (n is TaskNode) {
    return TextBlock(
      id: n.id,
      art: BlockArt.checkbox,
      text: text,
      marken: marken,
      einzug: n.indent,
      erledigt: n.isComplete,
      aufgabeId: n.metadata[aufgabeSchluessel] as String?,
    );
  }
  if (n is ListItemNode) {
    return TextBlock(
      id: n.id,
      art: n.type == ListItemType.ordered ? BlockArt.nummer : BlockArt.punkt,
      text: text,
      marken: marken,
      einzug: n.indent,
    );
  }
  final art = switch (n.metadata[_blockArtSchluessel]) {
    header1Attribution => BlockArt.ueberschrift1,
    header2Attribution => BlockArt.ueberschrift2,
    // Tiefere Überschriften gibt es in Erry nicht.
    header3Attribution ||
    header4Attribution ||
    header5Attribution ||
    header6Attribution => BlockArt.ueberschrift3,
    blockquoteAttribution => BlockArt.zitat,
    _ => BlockArt.absatz,
  };
  return TextBlock(id: n.id, art: art, text: text, marken: marken);
}

List<Marke> _marken(AttributedText t) {
  if (t.length == 0) return const [];
  final aus = <Marke>[];
  for (final s in t.getAttributionSpansByFilter((_) => true)) {
    final a = s.attribution;
    final art = switch (a) {
      boldAttribution => MarkenArt.fett,
      italicsAttribution => MarkenArt.kursiv,
      underlineAttribution => MarkenArt.unterstrichen,
      strikethroughAttribution => MarkenArt.durchgestrichen,
      codeAttribution => MarkenArt.code,
      LinkAttribution() => MarkenArt.link,
      _ => null, // z. B. Rechtschreibfehler: nicht speichern
    };
    if (art == null) continue;
    aus.add(
      Marke(
        art,
        s.start,
        s.end + 1,
        url: a is LinkAttribution ? a.plainTextUri : null,
      ),
    );
  }
  aus.sort(
    (x, y) => x.start != y.start
        ? x.start.compareTo(y.start)
        : x.art.index.compareTo(y.art.index),
  );
  return aus;
}
