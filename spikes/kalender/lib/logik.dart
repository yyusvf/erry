import 'package:sync/sync.dart';

/// Ein Termin aus dem Apple Kalender.
class Termin {
  Termin({
    required this.id,
    required this.titel,
    required this.start,
    required this.ende,
    required this.ganztaegig,
    required this.ort,
    required this.kalender,
    required this.farbe,
  });

  factory Termin.ausKanal(Map<Object?, Object?> m) => Termin(
    id: m['id']! as String,
    titel: m['titel']! as String,
    start: DateTime.fromMillisecondsSinceEpoch(m['start']! as int),
    ende: DateTime.fromMillisecondsSinceEpoch(m['ende']! as int),
    ganztaegig: m['ganztaegig']! as bool,
    ort: m['ort']! as String,
    kalender: m['kalender']! as String,
    farbe: m['farbe']! as String,
  );

  final String id;
  final String titel;
  final DateTime start;
  final DateTime ende;
  final bool ganztaegig;
  final String ort;
  final String kalender;
  final String farbe;
}

/// Kalender-Regel eines Projekts (KONZEPT.md, Abschnitt 8):
/// welcher Kalender und/oder welches Stichwort im Titel dazugehört.
class Regel {
  const Regel(this.projekt, {this.kalender, this.stichworte = const []});

  final String projekt;
  final String? kalender;
  final List<String> stichworte;

  bool passt(Termin t) {
    final kalenderPasst =
        kalender == null || t.kalender.toLowerCase() == kalender!.toLowerCase();
    final wortPasst =
        stichworte.isEmpty ||
        stichworte.any((w) => t.titel.toLowerCase().contains(w.toLowerCase()));
    return kalenderPasst && wortPasst;
  }
}

/// Ordnet jeden Termin dem ersten passenden Projekt zu.
/// Von Hand zugeordnete Termine haben Vorrang.
Map<String, String> zuordnen(
  List<Termin> termine,
  List<Regel> regeln, {
  Map<String, String> vonHand = const {},
}) => {
  for (final t in termine)
    if (vonHand[t.id] case final p?)
      t.id: p
    else if (regeln.where((r) => r.passt(t)).firstOrNull case final r?)
      t.id: r.projekt,
};

/// Spiegelt die Termine in den Sync, damit Windows sie anzeigen kann
/// (Windows hat keinen Zugriff auf den Apple Kalender).
/// Termine, die es nicht mehr gibt, landen im Papierkorb.
void spiegeln(Geraet g, List<Termin> termine, Set<String> bisher) {
  final jetzt = termine.map((t) => t.id).toSet();
  for (final t in termine) {
    void feld(String f, Object? w) {
      if (g.lesen('termin', t.id, f) != w) g.setzen('termin', t.id, f, w);
    }

    feld('titel', t.titel);
    feld('start', t.start.millisecondsSinceEpoch);
    feld('ende', t.ende.millisecondsSinceEpoch);
    feld('ganztaegig', t.ganztaegig);
    feld('ort', t.ort);
    feld('kalender', t.kalender);
    feld('farbe', t.farbe);
    if (g.lesen('termin', t.id, feldGeloescht) == true) {
      g.setzen('termin', t.id, feldGeloescht, false);
    }
  }
  for (final alt in bisher.difference(jetzt)) {
    g.loeschen('termin', alt);
  }
}
