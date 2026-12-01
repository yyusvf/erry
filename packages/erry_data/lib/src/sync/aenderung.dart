import 'hlc.dart';

/// Eine einzelne Änderung an einem Feld – die Einheit des Syncs.
class Aenderung {
  const Aenderung({
    required this.tabelle,
    required this.id,
    required this.feld,
    required this.wert,
    required this.hlc,
    this.basis,
  });

  factory Aenderung.ausJson(Map<String, Object?> j) => Aenderung(
    tabelle: j['t']! as String,
    id: j['i']! as String,
    feld: j['f']! as String,
    wert: j['w'],
    hlc: Hlc.parse(j['h']! as String),
    basis: j['b'] == null ? null : Hlc.parse(j['b']! as String),
  );

  final String tabelle;
  final String id;
  final String feld;

  /// JSON-fähiger Wert (Text, Zahl, Wahrheitswert, Liste oder null).
  final Object? wert;
  final Hlc hlc;

  /// Nur bei Text-Dokumenten: die Fassung, von der aus bearbeitet wurde.
  final Hlc? basis;

  bool get istDokument => basis != null;

  Map<String, Object?> get json => {
    't': tabelle,
    'i': id,
    'f': feld,
    'w': wert,
    'h': hlc.toString(),
    if (basis != null) 'b': basis.toString(),
  };
}
