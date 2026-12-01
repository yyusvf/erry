/// Die Modelle aus KONZEPT.md, Abschnitt 5.
///
/// Alle Modelle sind unveränderlich. Änderungen entstehen über `kopie(...)`.
/// Gelöscht wird nie endgültig: [geloeschtAm] markiert den Papierkorb.
library;

/// Wie lange Gelöschtes im Papierkorb sichtbar bleibt (KONZEPT.md, 9).
const Duration papierkorbDauer = Duration(days: 30);

/// Gemeinsames für alles, was in den Papierkorb kann.
mixin Papierkorbfaehig {
  DateTime? get geloeschtAm;

  bool get imPapierkorb => geloeschtAm != null;

  /// Im Papierkorb noch zu sehen? Danach nur noch ausgeblendet, nie gelöscht.
  bool imPapierkorbSichtbar(DateTime jetzt) =>
      geloeschtAm != null && jetzt.difference(geloeschtAm!) < papierkorbDauer;
}

/// Bereich: nur eine Gruppe in der Seitenleiste (z. B. Uni, Apps, Leben).
class Bereich with Papierkorbfaehig {
  const Bereich({
    required this.id,
    required this.name,
    required this.reihenfolge,
    this.geloeschtAm,
  });

  final String id;
  final String name;
  final String reihenfolge;
  @override
  final DateTime? geloeschtAm;

  Bereich kopie({String? name, String? reihenfolge, DateTime? geloeschtAm}) =>
      Bereich(
        id: id,
        name: name ?? this.name,
        reihenfolge: reihenfolge ?? this.reihenfolge,
        geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      );
}

/// Projekt = Übersicht + Seiten (KONZEPT.md, 4).
class Projekt with Papierkorbfaehig {
  const Projekt({
    required this.id,
    required this.bereichId,
    required this.name,
    required this.farbe,
    required this.reihenfolge,
    this.zieldatum,
    this.geloeschtAm,
  });

  final String id;
  final String bereichId;
  final String name;

  /// Index in die 8 Projekt-Punkte aus STIL.md (0 bis 7).
  final int farbe;
  final String reihenfolge;

  /// Abgabe- oder Zieldatum (nur das Datum zählt).
  final DateTime? zieldatum;
  @override
  final DateTime? geloeschtAm;

  Projekt kopie({
    String? bereichId,
    String? name,
    int? farbe,
    String? reihenfolge,
    DateTime? zieldatum,
    bool zieldatumEntfernen = false,
    DateTime? geloeschtAm,
  }) => Projekt(
    id: id,
    bereichId: bereichId ?? this.bereichId,
    name: name ?? this.name,
    farbe: farbe ?? this.farbe,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    zieldatum: zieldatumEntfernen ? null : (zieldatum ?? this.zieldatum),
    geloeschtAm: geloeschtAm ?? this.geloeschtAm,
  );
}

enum SeitenArt { board, text }

/// Seite eines Projekts: Board oder Text.
class Seite with Papierkorbfaehig {
  const Seite({
    required this.id,
    required this.projektId,
    required this.art,
    required this.titel,
    required this.reihenfolge,
    this.geloeschtAm,
  });

  final String id;
  final String projektId;
  final SeitenArt art;
  final String titel;
  final String reihenfolge;
  @override
  final DateTime? geloeschtAm;

  Seite kopie({String? titel, String? reihenfolge, DateTime? geloeschtAm}) =>
      Seite(
        id: id,
        projektId: projektId,
        art: art,
        titel: titel ?? this.titel,
        reihenfolge: reihenfolge ?? this.reihenfolge,
        geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      );
}

/// Aufgabe mit beliebig tiefen Unteraufgaben (KONZEPT.md, 8).
class Aufgabe with Papierkorbfaehig {
  const Aufgabe({
    required this.id,
    required this.projektId,
    required this.titel,
    required this.reihenfolge,
    this.elternId,
    this.notiz = '',
    this.faelligAm,
    this.geplantFuer,
    this.erledigtAm,
    this.geloeschtAm,
  });

  final String id;
  final String projektId;

  /// Übergeordnete Aufgabe, `null` für Aufgaben direkt im Projekt.
  final String? elternId;
  final String titel;
  final String notiz;

  /// Deadline.
  final DateTime? faelligAm;

  /// Wann du es machst – die „Einteilung“.
  final DateTime? geplantFuer;
  final DateTime? erledigtAm;
  final String reihenfolge;
  @override
  final DateTime? geloeschtAm;

  bool get erledigt => erledigtAm != null;

  /// Überfällig = fällig vor heute und nicht erledigt.
  bool ueberfaellig(DateTime jetzt) {
    final f = faelligAm;
    if (f == null || erledigt) return false;
    final heute = DateTime(jetzt.year, jetzt.month, jetzt.day);
    return DateTime(f.year, f.month, f.day).isBefore(heute);
  }

  Aufgabe kopie({
    String? titel,
    String? notiz,
    String? elternId,
    bool elternEntfernen = false,
    DateTime? faelligAm,
    bool faelligEntfernen = false,
    DateTime? geplantFuer,
    bool geplantEntfernen = false,
    DateTime? erledigtAm,
    bool erledigtEntfernen = false,
    String? reihenfolge,
    DateTime? geloeschtAm,
  }) => Aufgabe(
    id: id,
    projektId: projektId,
    elternId: elternEntfernen ? null : (elternId ?? this.elternId),
    titel: titel ?? this.titel,
    notiz: notiz ?? this.notiz,
    faelligAm: faelligEntfernen ? null : (faelligAm ?? this.faelligAm),
    geplantFuer: geplantEntfernen ? null : (geplantFuer ?? this.geplantFuer),
    erledigtAm: erledigtEntfernen ? null : (erledigtAm ?? this.erledigtAm),
    reihenfolge: reihenfolge ?? this.reihenfolge,
    geloeschtAm: geloeschtAm ?? this.geloeschtAm,
  );
}

/// Welche Termine aus dem Apple Kalender zu einem Projekt gehören
/// (KONZEPT.md, 8): Kalender und/oder Stichworte im Titel, oder – mit
/// [terminId] – ein einzelner, von Hand zugeordneter Termin.
class KalenderRegel with Papierkorbfaehig {
  const KalenderRegel({
    required this.id,
    required this.projektId,
    this.kalender,
    this.stichworte = const [],
    this.terminId,
    this.geloeschtAm,
  });

  final String id;
  final String projektId;
  final String? kalender;
  final List<String> stichworte;

  /// Gesetzt bei einer Zuordnung von Hand: gilt nur für diesen Termin.
  final String? terminId;
  @override
  final DateTime? geloeschtAm;

  bool get vonHand => terminId != null;

  /// Passt die Regel auf einen Termin mit [titel] aus [terminKalender]?
  /// Eine Regel ohne Kalender und ohne Stichworte passt auf nichts.
  bool passt(String titel, String terminKalender) {
    if (imPapierkorb || vonHand) return false;
    final k = kalender;
    if (k == null && stichworte.isEmpty) return false;
    final kalenderPasst =
        k == null || k.toLowerCase() == terminKalender.toLowerCase();
    final wortPasst =
        stichworte.isEmpty ||
        stichworte.any(
          (w) =>
              w.trim().isNotEmpty &&
              titel.toLowerCase().contains(w.trim().toLowerCase()),
        );
    return kalenderPasst && wortPasst;
  }

  KalenderRegel kopie({
    String? kalender,
    bool kalenderEntfernen = false,
    List<String>? stichworte,
    DateTime? geloeschtAm,
  }) => KalenderRegel(
    id: id,
    projektId: projektId,
    kalender: kalenderEntfernen ? null : (kalender ?? this.kalender),
    stichworte: stichworte ?? this.stichworte,
    terminId: terminId,
    geloeschtAm: geloeschtAm ?? this.geloeschtAm,
  );
}

/// Ein Termin aus dem Apple Kalender (KONZEPT.md, 8). Mac und iPhone lesen
/// ihn direkt und spiegeln ihn in den Sync; Windows zeigt die Spiegelung.
class Termin {
  const Termin({
    required this.id,
    required this.titel,
    required this.start,
    required this.ende,
    this.ganztaegig = false,
    this.ort = '',
    this.kalender = '',
    this.farbe = '',
    this.geloeschtAm,
  });

  /// Kennung aus dem Kalender plus Beginn (Serientermine haben je
  /// Vorkommen eine eigene Kennung). Auf Mac und iPhone gleich.
  final String id;
  final String titel;
  final DateTime start;
  final DateTime ende;
  final bool ganztaegig;
  final String ort;

  /// Name des Kalenders im Apple Kalender, z. B. „Uni“.
  final String kalender;

  /// Farbe des Kalenders als „#RRGGBB“.
  final String farbe;

  /// Nicht mehr im Kalender (oder außerhalb des gespiegelten Zeitraums).
  final DateTime? geloeschtAm;

  /// Liegt (ganz oder teilweise) an diesem Tag?
  bool amTag(DateTime tag) {
    final anfang = DateTime(tag.year, tag.month, tag.day);
    final morgen = DateTime(tag.year, tag.month, tag.day + 1);
    return start.isBefore(morgen) &&
        (ende.isAfter(anfang) || start.isAtSameMomentAs(anfang));
  }

  /// Gleicher Inhalt (für die Spiegelung: nur Geändertes schreiben).
  bool gleich(Termin o) =>
      o.id == id &&
      o.titel == titel &&
      o.start.isAtSameMomentAs(start) &&
      o.ende.isAtSameMomentAs(ende) &&
      o.ganztaegig == ganztaegig &&
      o.ort == ort &&
      o.kalender == kalender &&
      o.farbe == farbe &&
      (o.geloeschtAm == null) == (geloeschtAm == null);
}

/// Zu welchem Projekt gehört ein Termin? Von Hand Zugeordnetes hat
/// Vorrang, sonst die erste passende Regel. `null` = keinem Projekt.
String? projektFuerTermin(Termin t, Iterable<KalenderRegel> regeln) {
  for (final r in regeln) {
    if (r.vonHand && r.terminId == t.id && !r.imPapierkorb) return r.projektId;
  }
  for (final r in regeln) {
    if (r.passt(t.titel, t.kalender)) return r.projektId;
  }
  return null;
}
