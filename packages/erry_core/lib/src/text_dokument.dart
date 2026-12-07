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

  /// Als Markdown, z. B. für die lesbare Sicherung. Links und fett/kursiv
  /// bleiben erhalten; Erry-eigene Angaben (verbundene Aufgabe) entfallen.
  String get markdown {
    final aus = StringBuffer();
    var nummer = 0;
    for (final b in bloecke) {
      final t = _markdownText(b);
      final einzug = '  ' * b.einzug;
      nummer = b.art == BlockArt.nummer ? nummer + 1 : 0;
      aus.writeln(switch (b.art) {
        BlockArt.absatz => t,
        BlockArt.ueberschrift1 => '# $t',
        BlockArt.ueberschrift2 => '## $t',
        BlockArt.ueberschrift3 => '### $t',
        BlockArt.punkt => '$einzug- $t',
        BlockArt.nummer => '$einzug$nummer. $t',
        BlockArt.checkbox => '$einzug- [${b.erledigt ? 'x' : ' '}] $t',
        BlockArt.zitat => '> $t',
        BlockArt.trennlinie => '---',
        // Medien als normale Markdown-Verweise (PHASE-3.md, Schritt 4);
        // Dateien stehen unter ihrem Namen im Erry-Ordner im Drive.
        BlockArt.bild => '![${b.text}](${b.datei ?? ''})',
        BlockArt.link => '[${b.titel.isEmpty ? b.text : b.titel}](${b.text})',
        BlockArt.datei => '[${b.text}](${b.datei ?? ''})',
      });
    }
    return aus.toString().trimRight();
  }

  static String _markdownText(TextBlock b) {
    if (b.marken.isEmpty || b.istMedium) return b.text;
    // Marken von hinten einsetzen, damit die Positionen stimmen.
    final teile = b.text.split('');
    final einfuegen = <(int, String)>[];
    for (final m in b.marken) {
      if (m.ende > teile.length || m.start >= m.ende) continue;
      final (an, aus) = switch (m.art) {
        MarkenArt.fett => ('**', '**'),
        MarkenArt.kursiv => ('*', '*'),
        MarkenArt.durchgestrichen => ('~~', '~~'),
        MarkenArt.code => ('`', '`'),
        MarkenArt.unterstrichen => ('', ''),
        MarkenArt.link => ('[', '](${m.url ?? ''})'),
      };
      einfuegen
        ..add((m.ende, aus))
        ..add((m.start, an));
    }
    einfuegen.sort((x, y) => y.$1.compareTo(x.$1));
    for (final (pos, text) in einfuegen) {
      teile.insert(pos, text);
    }
    return teile.join();
  }

  /// Als HTML für die Zwischenablage (Feedback-Runde 1): Word, Pages,
  /// Notizen und Mail übernehmen so Überschriften, Listen und Marken.
  String get html {
    final aus = StringBuffer('<meta charset="utf-8">');
    // Offene Listen als Stapel (ul/ol); jede hat ein offenes <li>.
    final offen = <String>[];
    void schliessenBis(int tiefe) {
      while (offen.length > tiefe) {
        aus.write('</li></${offen.removeLast()}>');
      }
    }

    for (final b in bloecke) {
      final liste = switch (b.art) {
        BlockArt.punkt || BlockArt.checkbox => 'ul',
        BlockArt.nummer => 'ol',
        _ => null,
      };
      if (liste == null) {
        schliessenBis(0);
      } else {
        final tiefe = b.einzug + 1;
        schliessenBis(tiefe);
        if (offen.length == tiefe && offen.last != liste) {
          schliessenBis(tiefe - 1);
        }
        if (offen.length == tiefe) {
          aus.write('</li>');
        }
        while (offen.length < tiefe) {
          aus.write('<$liste>');
          offen.add(liste);
          if (offen.length < tiefe) aus.write('<li>');
        }
        aus.write('<li>');
      }
      final t = _htmlText(b);
      aus.write(switch (b.art) {
        BlockArt.absatz => '<p>$t</p>',
        BlockArt.ueberschrift1 => '<h1>$t</h1>',
        BlockArt.ueberschrift2 => '<h2>$t</h2>',
        BlockArt.ueberschrift3 => '<h3>$t</h3>',
        BlockArt.punkt || BlockArt.nummer => t,
        BlockArt.checkbox => '${b.erledigt ? '☑' : '☐'} $t',
        BlockArt.zitat => '<blockquote>$t</blockquote>',
        BlockArt.trennlinie => '<hr>',
        BlockArt.bild || BlockArt.datei => '<p>${_esc(b.text)}</p>',
        BlockArt.link =>
          '<p><a href="${_esc(b.text)}">'
              '${_esc(b.titel.isEmpty ? b.text : b.titel)}</a></p>',
      });
    }
    schliessenBis(0);
    return aus.toString();
  }

  static String _esc(String t) => t
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String _htmlText(TextBlock b) {
    if (b.istMedium) return _esc(b.text);
    final n = b.text.length;
    final an = List.generate(n + 1, (_) => <String>[]);
    final aus = List.generate(n + 1, (_) => <String>[]);
    for (final m in b.marken) {
      if (m.ende > n || m.start >= m.ende) continue;
      final (tagAn, tagAus) = switch (m.art) {
        MarkenArt.fett => ('<b>', '</b>'),
        MarkenArt.kursiv => ('<i>', '</i>'),
        MarkenArt.unterstrichen => ('<u>', '</u>'),
        MarkenArt.durchgestrichen => ('<s>', '</s>'),
        MarkenArt.code => ('<code>', '</code>'),
        MarkenArt.link => ('<a href="${_esc(m.url ?? '')}">', '</a>'),
      };
      an[m.start].add(tagAn);
      aus[m.ende].insert(0, tagAus);
    }
    final t = StringBuffer();
    for (var i = 0; i <= n; i++) {
      aus[i].forEach(t.write);
      an[i].forEach(t.write);
      if (i < n) t.write(_esc(b.text[i]));
    }
    return t.toString().replaceAll('\n', '<br>');
  }

  /// Als Klartext zum Kopieren: Aufzählungszeichen, Nummern und Kästchen
  /// bleiben sichtbar, Einzüge als Tabulator.
  String get kopiertext {
    final aus = <String>[];
    var nummer = <int, int>{};
    for (final b in bloecke) {
      final einzug = '\t' * b.einzug;
      if (b.art != BlockArt.nummer) {
        nummer = {};
      } else {
        nummer.removeWhere((tiefe, _) => tiefe > b.einzug);
      }
      aus.add(switch (b.art) {
        BlockArt.punkt => '$einzug• ${b.text}',
        BlockArt.nummer =>
          '$einzug${nummer.update(b.einzug, (x) => x + 1, ifAbsent: () => 1)}. '
              '${b.text}',
        BlockArt.checkbox => '$einzug${b.erledigt ? '☑' : '☐'} ${b.text}',
        BlockArt.trennlinie => '———',
        BlockArt.link => b.titel.isEmpty ? b.text : '${b.titel}\n${b.text}',
        _ => b.text,
      });
    }
    return aus.join('\n');
  }

  /// Reiner Text, z. B. für die Suche (bei Links auch der Titel).
  String get klartext => bloecke
      .map((b) => b.titel.isEmpty ? b.text : '${b.titel}\n${b.text}')
      .join('\n');

  /// Dateien, auf die Blöcke zeigen (Bilder, Dateien, Vorschaubilder).
  Set<String> get dateien => {for (final b in bloecke) ?b.datei};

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

  /// Ab PHASE-3.md, Schritt 4. [TextBlock.text] ist der Dateiname (Bild,
  /// Datei) oder die Adresse (Link): Ältere Apps zeigen ihn als Absatz.
  bild,
  link,
  datei,
}

/// Ein Block: Absatz, Überschrift, Listenpunkt, Checkbox, Zitat, Trennlinie,
/// Bild, Link-Karte oder Datei-Karte.
class TextBlock {
  const TextBlock({
    required this.id,
    required this.art,
    this.text = '',
    this.marken = const [],
    this.einzug = 0,
    this.erledigt = false,
    this.aufgabeId,
    this.datei,
    this.angaben = const {},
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
    datei: j['datei'] as String?,
    angaben: (j['angaben'] as Map?)?.cast<String, Object?>() ?? const {},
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

  /// Bei Bildern und Dateien die abgelegte Datei, bei Links das
  /// Vorschaubild (Name nach Inhalt, siehe `Dateien`).
  final String? datei;

  /// Weitere Angaben zu Medien, z. B. [titelSchluessel] oder
  /// [anteilSchluessel]. Unbekannte bleiben beim Speichern erhalten.
  final Map<String, Object?> angaben;

  /// Titel einer Link-Karte.
  static const titelSchluessel = 'titel';

  /// Beschreibung einer Link-Karte.
  static const beschreibungSchluessel = 'beschreibung';

  /// „fertig“, sobald Titel und Bild eines Links geholt sind.
  static const standSchluessel = 'linkStand';

  /// Größe einer Datei in Bytes.
  static const bytesSchluessel = 'bytes';

  /// Bildgröße in Pixeln (für den Platz, bevor das Bild geladen ist).
  static const breiteSchluessel = 'breite';
  static const hoeheSchluessel = 'hoehe';

  /// Anteil der Lesebreite bei Bildern: 1 (voll) oder 0.5 (kleiner).
  static const anteilSchluessel = 'anteil';

  bool get istMedium =>
      art == BlockArt.bild || art == BlockArt.link || art == BlockArt.datei;

  String get titel =>
      art == BlockArt.link ? angaben[titelSchluessel] as String? ?? '' : '';

  double get anteil => (angaben[anteilSchluessel] as num?)?.toDouble() ?? 1;

  TextBlock kopie({String? datei, Map<String, Object?>? angaben}) => TextBlock(
    id: id,
    art: art,
    text: text,
    marken: marken,
    einzug: einzug,
    erledigt: erledigt,
    aufgabeId: aufgabeId,
    datei: datei ?? this.datei,
    angaben: angaben ?? this.angaben,
  );

  Map<String, Object?> get json => {
    'id': id,
    'art': art.name,
    if (text.isNotEmpty) 'text': text,
    if (marken.isNotEmpty) 'marken': [for (final m in marken) m.json],
    if (einzug != 0) 'einzug': einzug,
    if (erledigt) 'erledigt': true,
    'aufgabe': ?aufgabeId,
    'datei': ?datei,
    if (angaben.isNotEmpty) 'angaben': angaben,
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
