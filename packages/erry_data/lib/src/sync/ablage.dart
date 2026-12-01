/// Gemeinsame Ablage aller Geräte (im Alltag: der Ordner „Erry/sync“ im
/// eigenen Google Drive, siehe erry_drive).
///
/// - Bündel: pro Gerät fortlaufend nummerierte Dateien mit Änderungen.
///   Jedes Gerät schreibt nur seine eigenen – so gibt es beim Hochladen
///   keine Konflikte.
/// - Stände: je Gerät ein Gesamtstand, damit neue Geräte schnell starten
///   und alte Bündel aufgeräumt werden können.
abstract class Ablage {
  Future<void> buendelSchreiben(String geraet, int nummer, String inhalt);

  /// Je Gerät: höchste Bündelnummer + 1.
  Future<Map<String, int>> buendelAnzahl();
  Future<String> buendelLesen(String geraet, int nummer);

  /// Entfernt ein Bündel (im Drive: in den Papierkorb, nie endgültig).
  Future<void> buendelEntfernen(String geraet, int nummer);

  Future<void> standSchreiben(String geraet, String inhalt);

  /// Alle Gesamtstände, je Gerät der neueste.
  Future<Map<String, String>> staendeLesen();
}

/// Ablage im Arbeitsspeicher, für Tests. Kann Ausfälle simulieren.
class SpeicherAblage implements Ablage {
  final Map<String, Map<int, String>> buendel = {};
  final Map<String, String> staende = {};

  /// Wird vor jedem Zugriff gefragt; `true` = Zugriff schlägt fehl.
  bool Function() ausfall = () => false;

  void _pruefen() {
    if (ausfall()) throw const AblageNichtErreichbar();
  }

  @override
  Future<void> buendelSchreiben(
    String geraet,
    int nummer,
    String inhalt,
  ) async {
    _pruefen();
    buendel.putIfAbsent(geraet, () => {})[nummer] = inhalt;
  }

  @override
  Future<Map<String, int>> buendelAnzahl() async {
    _pruefen();
    return {
      for (final e in buendel.entries)
        if (e.value.isNotEmpty)
          e.key: e.value.keys.reduce((a, b) => a > b ? a : b) + 1,
    };
  }

  @override
  Future<String> buendelLesen(String geraet, int nummer) async {
    _pruefen();
    final b = buendel[geraet]?[nummer];
    if (b == null) throw StateError('Bündel fehlt: $geraet $nummer');
    return b;
  }

  @override
  Future<void> buendelEntfernen(String geraet, int nummer) async {
    _pruefen();
    buendel[geraet]?.remove(nummer);
  }

  @override
  Future<void> standSchreiben(String geraet, String inhalt) async {
    _pruefen();
    staende[geraet] = inhalt;
  }

  @override
  Future<Map<String, String>> staendeLesen() async {
    _pruefen();
    return Map.of(staende);
  }
}

/// Die Ablage ist gerade nicht erreichbar (offline o. ä.).
class AblageNichtErreichbar implements Exception {
  const AblageNichtErreichbar();

  @override
  String toString() => 'Ablage nicht erreichbar';
}
