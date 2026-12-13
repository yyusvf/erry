import 'modelle.dart';

/// Was ein Board-Element ist (KONZEPT.md, 6; PHASE-2.md).
/// Arten von Board-Elementen. `gruppe` ist unsichtbar und hält nur ihre
/// Elemente zusammen (PHASE-4.md, Schritt 2); `rahmen` ist ein Blatt in
/// Papierformat, das seinen Inhalt an den Kanten abschneidet (Schritt 3),
/// der Name steht in `inhalt`. `ebene` ist eine Ebene des Boards (Schritt 5):
/// Name in `inhalt`, Reihenfolge wie bei Elementen, sichtbar, gesperrt und
/// Deckkraft im Stil.
enum ElementArt {
  text,
  notiz,
  form,
  bild,
  pdf,
  datei,
  link,
  gruppe,
  rahmen,
  ebene,

  /// Freihand-Strich (Phase 4): Punkte im Stil (`punkte`), relativ zum
  /// Rechteck, damit er beim Skalieren mitgeht.
  freihand,
}

/// Ein Element auf einem Board.
///
/// Geometrie in Board-Koordinaten (1 = 1 Punkt bei Zoom 100 %); [x] und [y]
/// sind die linke obere Ecke vor der Drehung, gedreht wird um die Mitte.
/// Aussehen steht in [stil] (z. B. `fuellung`, `rahmenFarbe`,
/// `schriftGroesse`); jeder Stil-Wert synchronisiert einzeln.
class BoardElement with Papierkorbfaehig {
  const BoardElement({
    required this.id,
    required this.seiteId,
    required this.art,
    required this.x,
    required this.y,
    required this.breite,
    required this.hoehe,
    required this.reihenfolge,
    this.drehung = 0,
    this.inhalt = '',
    this.datei,
    this.stil = const {},
    this.geloeschtAm,
    this.eltern,
    this.ebene,
    this.stilId,
  });

  factory BoardElement.ausFeldern(String id, Map<String, Object?> f) {
    double zahl(String k) => (f[k] as num?)?.toDouble() ?? 0;
    final g = f['geloeschtAm'];
    return BoardElement(
      id: id,
      seiteId: f['seiteId']! as String,
      art:
          ElementArt.values.asNameMap()[f['art']] ??
          ElementArt.text, // unbekannte Art einer neueren App: als Text
      x: zahl('x'),
      y: zahl('y'),
      breite: zahl('breite'),
      hoehe: zahl('hoehe'),
      drehung: zahl('drehung'),
      reihenfolge: f['reihenfolge']! as String,
      inhalt: f['inhalt'] as String? ?? '',
      datei: f['datei'] as String?,
      stil: {
        for (final e in f.entries)
          if (e.key.startsWith('s.') && e.value != null)
            e.key.substring(2): e.value,
      },
      geloeschtAm: g == null ? null : DateTime.parse(g as String),
      eltern: f['eltern'] as String?,
      ebene: f['ebene'] as String?,
      stilId: f['stilId'] as String?,
    );
  }
  final String id;
  final String seiteId;
  final ElementArt art;
  final double x;
  final double y;
  final double breite;
  final double hoehe;

  /// Drehung im Bogenmaß, um die Mitte.
  final double drehung;

  /// Zeichenreihenfolge (fraktionaler Index wie bei Listen): später = oben.
  final String reihenfolge;

  /// Text bei Text und Notiz, Formart bei Formen
  /// (`rechteck`, `ellipse`, `linie`).
  final String inhalt;

  /// Bei Bild und PDF: Kennung der Datei (Inhalts-Prüfsumme).
  final String? datei;

  final Map<String, Object?> stil;

  @override
  final DateTime? geloeschtAm;

  /// Gruppe oder Rahmen, zu der das Element gehört (KONZEPT.md, 5).
  final String? eltern;

  /// Ebene der Seite; null = unterste Ebene (PHASE-4.md, Schritt 5).
  final String? ebene;

  /// Benannter Stil, dessen Werte das Element übernimmt (Schritt 6).
  final String? stilId;

  /// Alle Felder als flache Karte, wie sie der Sync speichert. Stil-Werte
  /// stehen einzeln unter `s.<name>`, damit zwei Geräte verschiedene
  /// Stil-Werte gleichzeitig ändern können.
  Map<String, Object?> get felder => {
    'seiteId': seiteId,
    'art': art.name,
    'x': x,
    'y': y,
    'breite': breite,
    'hoehe': hoehe,
    'drehung': drehung,
    'reihenfolge': reihenfolge,
    'inhalt': inhalt,
    'datei': datei,
    for (final e in stil.entries) 's.${e.key}': e.value,
    'geloeschtAm': geloeschtAm?.toIso8601String(),
    'eltern': eltern,
    'ebene': ebene,
    'stilId': stilId,
  };

  /// Pflichtfelder: Erst wenn alle da sind, ist ein Element sichtbar.
  static const pflicht = [
    'seiteId',
    'art',
    'x',
    'y',
    'breite',
    'hoehe',
    'reihenfolge',
  ];

  static bool vollstaendig(Map<String, Object?> f) =>
      pflicht.every((k) => f[k] != null);
}

/// Eine Änderung an einem Element: die betroffenen Felder vorher und
/// nachher (nur diese, nicht das ganze Element).
///
/// [tabelle] ist meist `element`; so kann eine Board-Operation auch einen
/// Eingangs-Eintrag als einsortiert markieren und ⌘Z holt beides zurück
/// (PHASE-3.md, Schritt 3).
class ElementAenderung {
  const ElementAenderung(
    this.id, {
    required this.vorher,
    required this.nachher,
    this.tabelle = elementTabelle,
  });

  /// Tabellenname der Board-Elemente im Sync.
  static const elementTabelle = 'element';

  final String id;
  final String tabelle;
  final Map<String, Object?> vorher;
  final Map<String, Object?> nachher;

  ElementAenderung get umgekehrt =>
      ElementAenderung(id, vorher: nachher, nachher: vorher, tabelle: tabelle);
}

/// Eine Operation auf dem Board (KONZEPT.md, 6): steuert Rückgängig,
/// Speichern und Sync gleichermaßen. Kann mehrere Elemente betreffen
/// (z. B. eine verschobene Auswahl).
class BoardOperation {
  const BoardOperation(this.name, this.aenderungen);

  /// Für „Rückgängig: Verschieben“ usw.
  final String name;
  final List<ElementAenderung> aenderungen;

  bool get leer => aenderungen.isEmpty;

  /// Die Gegen-Operation zum Rückgängigmachen.
  BoardOperation get umgekehrt =>
      BoardOperation(name, [for (final a in aenderungen.reversed) a.umgekehrt]);

  /// Neues Element anlegen. Rückgängig legt es in den Papierkorb.
  static BoardOperation anlegen(
    List<BoardElement> elemente, {
    required DateTime jetzt,
    String name = 'Hinzufügen',
  }) => BoardOperation(name, [
    for (final e in elemente)
      ElementAenderung(
        e.id,
        vorher: {'geloeschtAm': jetzt.toIso8601String()},
        nachher: e.felder,
      ),
  ]);

  /// Elemente in den Papierkorb (Löschen auf dem Board).
  static BoardOperation loeschen(
    List<BoardElement> elemente, {
    required DateTime jetzt,
  }) => BoardOperation('Löschen', [
    for (final e in elemente)
      ElementAenderung(
        e.id,
        vorher: {'geloeschtAm': null},
        nachher: {'geloeschtAm': jetzt.toIso8601String()},
      ),
  ]);

  /// Felder mehrerer Elemente ändern, z. B. Position nach dem Ziehen.
  /// [neu] liefert pro Element nur die geänderten Felder.
  static BoardOperation aendern(
    String name,
    List<BoardElement> elemente,
    Map<String, Object?> Function(BoardElement) neu,
  ) => BoardOperation(name, [
    for (final e in elemente)
      if (neu(e) case final n when n.isNotEmpty)
        ElementAenderung(
          e.id,
          vorher: {for (final k in n.keys) k: e.felder[k]},
          nachher: n,
        ),
  ]);
}

/// Rückgängig und Wiederholen pro Board (nur in dieser Sitzung).
class Verlauf {
  final List<BoardOperation> _zurueck = [];
  final List<BoardOperation> _vor = [];

  /// So viele Schritte werden gemerkt.
  static const tiefe = 200;

  bool get kannZurueck => _zurueck.isNotEmpty;
  bool get kannVor => _vor.isNotEmpty;
  String? get naechstesZurueck => _zurueck.lastOrNull?.name;

  /// Eine ausgeführte Operation merken.
  void merken(BoardOperation op) {
    if (op.leer) return;
    _zurueck.add(op);
    if (_zurueck.length > tiefe) _zurueck.removeAt(0);
    _vor.clear();
  }

  /// Liefert die Operation, die rückgängig macht (oder null).
  BoardOperation? zurueck() {
    if (_zurueck.isEmpty) return null;
    final op = _zurueck.removeLast();
    _vor.add(op);
    return op.umgekehrt;
  }

  /// Liefert die Operation zum Wiederholen (oder null).
  BoardOperation? vor() {
    if (_vor.isEmpty) return null;
    final op = _vor.removeLast();
    _zurueck.add(op);
    return op;
  }
}

/// Standard für neue Elemente einer Art (KONZEPT.md, 6): für die ganze App
/// ([projektId] null) oder für ein Projekt, das ihn überschreibt.
///
/// Die Kennung ergibt sich aus Geltung und Art. So legen zwei Geräte nie
/// zwei Standards für dasselbe an; jeder Stil-Wert synchronisiert einzeln.
class BoardStandard {
  const BoardStandard({
    required this.art,
    this.projektId,
    this.stil = const {},
  });

  factory BoardStandard.ausFeldern(Map<String, Object?> f) => BoardStandard(
    art: ElementArt.values.asNameMap()[f['art']] ?? ElementArt.text,
    projektId: f['projektId'] as String?,
    stil: {
      for (final e in f.entries)
        if (e.key.startsWith('s.') && e.value != null)
          e.key.substring(2): e.value,
    },
  );

  final ElementArt art;
  final String? projektId;
  final Map<String, Object?> stil;

  String get id => idFuer(art, projektId);

  static String idFuer(ElementArt art, String? projektId) =>
      '${projektId ?? 'app'}:${art.name}';

  Map<String, Object?> get felder => {
    'art': art.name,
    'projektId': projektId,
    for (final e in stil.entries) 's.${e.key}': e.value,
  };
}

/// Benannter Stil (PHASE-4.md, Schritt 6): Werte für Board-Elemente unter
/// einem Namen, für ein Projekt oder ([projektId] leer) die ganze App.
/// Elemente verweisen über `stilId` darauf; ihr eigener Stil zählt nur
/// noch als Abweichung.
class BenannterStil {
  const BenannterStil({
    required this.id,
    required this.name,
    this.projektId,
    this.stil = const {},
    this.geloeschtAm,
  });

  factory BenannterStil.ausFeldern(String id, Map<String, Object?> f) {
    final g = f['geloeschtAm'];
    return BenannterStil(
      id: id,
      name: f['name'] as String? ?? '',
      projektId: f['projektId'] as String?,
      stil: {
        for (final e in f.entries)
          if (e.key.startsWith('s.') && e.value != null)
            e.key.substring(2): e.value,
      },
      geloeschtAm: g == null ? null : DateTime.parse(g as String),
    );
  }

  /// Tabellenname im Sync.
  static const tabelle = 'stil';

  final String id;
  final String name;
  final String? projektId;
  final Map<String, Object?> stil;
  final DateTime? geloeschtAm;

  Map<String, Object?> get felder => {
    'name': name,
    'projektId': projektId,
    for (final e in stil.entries) 's.${e.key}': e.value,
    'geloeschtAm': geloeschtAm?.toIso8601String(),
  };
}
