import 'modelle.dart';

/// Was im Eingang liegt (KONZEPT.md, 4 und 5; PHASE-3.md, Schritt 3).
enum EingangArt { datei, link }

/// Schnell Gesammeltes, das noch keinem Projekt gehört: eine Datei (Foto,
/// PDF, jedes Format) oder ein Link, mit kurzer Notiz.
///
/// Einsortiert wird nichts gelöscht: [einsortiertAm] blendet den Eintrag
/// aus, die Datei lebt in der Seite weiter.
class EingangEintrag with Papierkorbfaehig {
  const EingangEintrag({
    required this.id,
    required this.art,
    required this.inhalt,
    required this.erstelltAm,
    this.datei,
    this.notiz = '',
    this.angaben = const {},
    this.einsortiertAm,
    this.geloeschtAm,
  });

  factory EingangEintrag.ausFeldern(String id, Map<String, Object?> f) {
    DateTime? datum(String k) =>
        f[k] == null ? null : DateTime.parse(f[k]! as String);
    return EingangEintrag(
      id: id,
      art: EingangArt.values.asNameMap()[f['art']] ?? EingangArt.datei,
      inhalt: f['inhalt'] as String? ?? '',
      datei: f['datei'] as String?,
      notiz: f['notiz'] as String? ?? '',
      angaben: {
        for (final e in f.entries)
          if (e.key.startsWith('a.') && e.value != null)
            e.key.substring(2): e.value,
      },
      erstelltAm: datum('erstelltAm') ?? DateTime(2000),
      einsortiertAm: datum('einsortiertAm'),
      geloeschtAm: datum('geloeschtAm'),
    );
  }

  /// Tabellenname im Sync (Teil des Sync-Formats).
  static const tabelle = 'eingang';

  final String id;
  final EingangArt art;

  /// Dateiname bzw. Adresse des Links.
  final String inhalt;

  /// Abgelegte Datei (bei Links: das Vorschaubild).
  final String? datei;
  final String notiz;

  /// Weitere Angaben wie bei Board-Elementen (`bytes`, `titel`,
  /// `beschreibung`, `linkStand`); im Sync jede einzeln als `a.<name>`.
  final Map<String, Object?> angaben;
  final DateTime erstelltAm;
  final DateTime? einsortiertAm;
  @override
  final DateTime? geloeschtAm;

  /// Noch im Eingang zu sehen.
  bool get offen => einsortiertAm == null && geloeschtAm == null;

  Map<String, Object?> get felder => {
    'art': art.name,
    'inhalt': inhalt,
    'datei': datei,
    'notiz': notiz,
    for (final e in angaben.entries) 'a.${e.key}': e.value,
    'erstelltAm': erstelltAm.toIso8601String(),
    'einsortiertAm': einsortiertAm?.toIso8601String(),
    'geloeschtAm': geloeschtAm?.toIso8601String(),
  };

  static bool vollstaendig(Map<String, Object?> f) =>
      f['art'] != null && f['inhalt'] != null && f['erstelltAm'] != null;
}
