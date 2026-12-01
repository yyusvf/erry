import 'dart:convert';

/// Inhalt einer Text-Seite in Errys eigenem Format (KONZEPT.md, 7).
///
/// Bewusst unabhängig vom Editor: Der Editor wird beim Öffnen aus diesem
/// Format befüllt und beim Speichern zurückübersetzt. So lässt er sich
/// später austauschen, ohne gespeicherte Seiten anzufassen.
///
/// Gespeichert wird als JSON:
/// `{"v":1,"bloecke":[{"id":"…","art":"absatz","text":"…","marken":[…]}]}`
class TextDokument {
  const TextDokument(this.bloecke);

  /// Ein leeres Dokument mit einem leeren Absatz.
  factory TextDokument.leer(String id) =>
      TextDokument([TextBlock(id: id, art: BlockArt.absatz, text: '')]);

  /// Liest ein Dokument. Unbekannte Block-Arten werden zu Absätzen, damit
  /// eine ältere App eine neuere Seite zumindest als Text zeigt.
  factory TextDokument.lesen(String kodiert) {
    final j = jsonDecode(kodiert) as Map<String, Object?>;
    return TextDokument([
      for (final b in (j['bloecke']! as List).cast<Map<String, Object?>>())
        TextBlock.ausJson(b),
    ]);
  }

  final List<TextBlock> bloecke;

  static const version = 1;

  Map<String, Object?> get json => {
    'v': version,
    'bloecke': [for (final b in bloecke) b.json],
  };

  String kodieren() => jsonEncode(json);

  /// Reiner Text, z. B. für die Suche.
  String get klartext => bloecke.map((b) => b.text).join('\n');

  @override
  bool operator ==(Object other) =>
      other is TextDokument && kodieren() == other.kodieren();

  @override
  int get hashCode => kodieren().hashCode;
}

enum BlockArt {
  absatz,
  ueberschrift1,
  ueberschrift2,
  ueberschrift3,
  punkt,
  nummer,
  checkbox,
  zitat,
  trennlinie,
}

/// Ein Block: Absatz, Überschrift, Listenpunkt, Checkbox, Zitat, Trennlinie.
class TextBlock {
  const TextBlock({
    required this.id,
    required this.art,
    this.text = '',
    this.marken = const [],
    this.einzug = 0,
    this.erledigt = false,
    this.aufgabeId,
  });

  factory TextBlock.ausJson(Map<String, Object?> j) => TextBlock(
    id: j['id']! as String,
    art: BlockArt.values.asNameMap()[j['art']] ?? BlockArt.absatz,
    text: j['text'] as String? ?? '',
    marken: [
      for (final m in (j['marken'] as List? ?? const []).cast<List<Object?>>())
        Marke.ausJson(m),
    ],
    einzug: j['einzug'] as int? ?? 0,
    erledigt: j['erledigt'] as bool? ?? false,
    aufgabeId: j['aufgabe'] as String?,
  );

  final String id;
  final BlockArt art;
  final String text;
  final List<Marke> marken;

  /// Einrückung bei Listen und Checkboxen (0 = keine).
  final int einzug;

  /// Nur bei Checkboxen.
  final bool erledigt;

  /// Wenn die Zeile zur Aufgabe gemacht wurde: die verbundene Aufgabe.
  final String? aufgabeId;

  Map<String, Object?> get json => {
    'id': id,
    'art': art.name,
    if (text.isNotEmpty) 'text': text,
    if (marken.isNotEmpty) 'marken': [for (final m in marken) m.json],
    if (einzug != 0) 'einzug': einzug,
    if (erledigt) 'erledigt': true,
    'aufgabe': ?aufgabeId,
  };
}

enum MarkenArt { fett, kursiv, unterstrichen, durchgestrichen, code, link }

/// Hervorhebung eines Textabschnitts [start] bis [ende] (ende exklusiv).
class Marke {
  const Marke(this.art, this.start, this.ende, {this.url});

  factory Marke.ausJson(List<Object?> j) => Marke(
    MarkenArt.values.asNameMap()[j[0]] ?? MarkenArt.fett,
    j[1]! as int,
    j[2]! as int,
    url: j.length > 3 ? j[3] as String? : null,
  );

  final MarkenArt art;
  final int start;
  final int ende;

  /// Nur bei Links.
  final String? url;

  List<Object?> get json => [art.name, start, ende, ?url];
}
