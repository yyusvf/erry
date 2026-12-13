import 'package:erry_core/erry_core.dart';

/// Übersetzt Modelle in Felder (für den Sync) und zurück.
///
/// Feldnamen und Tabellennamen sind Teil des Sync-Formats: Sie werden nie
/// umbenannt, nur ergänzt. Alte Geräte ignorieren unbekannte Felder.
abstract final class Kodierung {
  static const bereich = 'bereich';
  static const projekt = 'projekt';
  static const seite = 'seite';
  static const aufgabe = 'aufgabe';
  static const regel = 'regel';
  static const termin = 'termin';
  static const element = 'element';
  static const standard = 'standard';
  static const eingang = EingangEintrag.tabelle;
  static const stil = BenannterStil.tabelle;

  static const tabellen = [
    bereich,
    projekt,
    seite,
    aufgabe,
    regel,
    termin,
    element,
    standard,
    eingang,
    stil,
  ];

  static String? _datum(DateTime? d) => d?.toIso8601String();
  static DateTime? _alsDatum(Object? w) =>
      w == null ? null : DateTime.parse(w as String);

  static Map<String, Object?> vonBereich(Bereich b) => {
    'name': b.name,
    'reihenfolge': b.reihenfolge,
    'geloeschtAm': _datum(b.geloeschtAm),
  };

  static Map<String, Object?> vonProjekt(Projekt p) => {
    'bereichId': p.bereichId,
    'name': p.name,
    'farbe': p.farbe,
    'reihenfolge': p.reihenfolge,
    'zieldatum': _datum(p.zieldatum),
    'geloeschtAm': _datum(p.geloeschtAm),
  };

  static Map<String, Object?> vonSeite(Seite s) => {
    'projektId': s.projektId,
    'art': s.art.name,
    'titel': s.titel,
    'reihenfolge': s.reihenfolge,
    'geloeschtAm': _datum(s.geloeschtAm),
  };

  static Map<String, Object?> vonAufgabe(Aufgabe a) => {
    'projektId': a.projektId,
    'elternId': a.elternId,
    'titel': a.titel,
    'notiz': a.notiz,
    'faelligAm': _datum(a.faelligAm),
    'geplantFuer': _datum(a.geplantFuer),
    'erledigtAm': _datum(a.erledigtAm),
    'reihenfolge': a.reihenfolge,
    'geloeschtAm': _datum(a.geloeschtAm),
  };

  static Map<String, Object?> vonRegel(KalenderRegel r) => {
    'projektId': r.projektId,
    'kalender': r.kalender,
    'stichworte': r.stichworte,
    'terminId': r.terminId,
    'geloeschtAm': _datum(r.geloeschtAm),
  };

  /// Zeiten als Millisekunden (UTC), damit Geräte in anderen Zeitzonen
  /// denselben Zeitpunkt lesen.
  static Map<String, Object?> vonTermin(Termin t) => {
    'titel': t.titel,
    'start': t.start.millisecondsSinceEpoch,
    'ende': t.ende.millisecondsSinceEpoch,
    'ganztaegig': t.ganztaegig,
    'ort': t.ort,
    'kalender': t.kalender,
    'farbe': t.farbe,
    'geloeschtAm': _datum(t.geloeschtAm),
  };

  /// Pflichtfelder je Tabelle: Erst wenn alle da sind, wird der Eintrag
  /// sichtbar (beim Sync können Felder in beliebiger Reihenfolge eintreffen).
  static const _pflicht = {
    bereich: ['name', 'reihenfolge'],
    projekt: ['bereichId', 'name', 'farbe', 'reihenfolge'],
    seite: ['projektId', 'art', 'titel', 'reihenfolge'],
    aufgabe: ['projektId', 'titel', 'reihenfolge'],
    regel: ['projektId'],
    termin: ['titel', 'start', 'ende'],
    standard: ['art'],
    stil: ['name'],
  };

  /// Unbekannte Tabellen (von einer neueren App) bleiben unsichtbar.
  static bool vollstaendig(String tabelle, Map<String, Object?> f) =>
      switch (tabelle) {
        element => BoardElement.vollstaendig(f),
        eingang => EingangEintrag.vollstaendig(f),
        _ => _pflicht[tabelle]?.every((k) => f[k] != null) ?? false,
      };

  static Bereich zuBereich(String id, Map<String, Object?> f) => Bereich(
    id: id,
    name: f['name']! as String,
    reihenfolge: f['reihenfolge']! as String,
    geloeschtAm: _alsDatum(f['geloeschtAm']),
  );

  static Projekt zuProjekt(String id, Map<String, Object?> f) => Projekt(
    id: id,
    bereichId: f['bereichId']! as String,
    name: f['name']! as String,
    farbe: (f['farbe']! as num).toInt(),
    reihenfolge: f['reihenfolge']! as String,
    zieldatum: _alsDatum(f['zieldatum']),
    geloeschtAm: _alsDatum(f['geloeschtAm']),
  );

  static Seite zuSeite(String id, Map<String, Object?> f) => Seite(
    id: id,
    projektId: f['projektId']! as String,
    art: SeitenArt.values.byName(f['art']! as String),
    titel: f['titel']! as String,
    reihenfolge: f['reihenfolge']! as String,
    geloeschtAm: _alsDatum(f['geloeschtAm']),
  );

  static Aufgabe zuAufgabe(String id, Map<String, Object?> f) => Aufgabe(
    id: id,
    projektId: f['projektId']! as String,
    elternId: f['elternId'] as String?,
    titel: f['titel']! as String,
    notiz: (f['notiz'] as String?) ?? '',
    faelligAm: _alsDatum(f['faelligAm']),
    geplantFuer: _alsDatum(f['geplantFuer']),
    erledigtAm: _alsDatum(f['erledigtAm']),
    reihenfolge: f['reihenfolge']! as String,
    geloeschtAm: _alsDatum(f['geloeschtAm']),
  );

  static KalenderRegel zuRegel(String id, Map<String, Object?> f) =>
      KalenderRegel(
        id: id,
        projektId: f['projektId']! as String,
        kalender: f['kalender'] as String?,
        stichworte: [...?(f['stichworte'] as List?)?.cast<String>()],
        terminId: f['terminId'] as String?,
        geloeschtAm: _alsDatum(f['geloeschtAm']),
      );

  static Termin zuTermin(String id, Map<String, Object?> f) => Termin(
    id: id,
    titel: f['titel']! as String,
    start: DateTime.fromMillisecondsSinceEpoch((f['start']! as num).toInt()),
    ende: DateTime.fromMillisecondsSinceEpoch((f['ende']! as num).toInt()),
    ganztaegig: f['ganztaegig'] as bool? ?? false,
    ort: f['ort'] as String? ?? '',
    kalender: f['kalender'] as String? ?? '',
    farbe: f['farbe'] as String? ?? '',
    geloeschtAm: _alsDatum(f['geloeschtAm']),
  );
}
