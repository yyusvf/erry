/// Sync-Kern aus Phase 0, Schritt 6 (KONZEPT.md, Abschnitt 9).
///
/// - Jedes Gerät hat alle Daten lokal.
/// - Jede Änderung wird als [Aenderung] ins lokale Protokoll geschrieben und
///   gebündelt in die [Ablage] (später: der Erry-Ordner im Google Drive).
/// - Andere Geräte holen neue Bündel und spielen sie ein.
/// - Pro Feld gewinnt die neueste Änderung nach [Hlc] (Hybrid Logical Clock).
/// - Text-Dokumente: Wurde dieselbe Fassung auf zwei Geräten weiter-
///   bearbeitet, bleibt die unterlegene als Konfliktkopie erhalten.
library;

import 'dart:convert';
import 'dart:math' as math;

// ---------------------------------------------------------------------------
// Zeitlogik
// ---------------------------------------------------------------------------

/// Hybrid Logical Clock: Wanduhrzeit plus Zähler plus Gerät.
/// Bleibt richtig sortiert, auch wenn Geräte-Uhren falsch gehen.
class Hlc implements Comparable<Hlc> {
  const Hlc(this.millis, this.zaehler, this.geraet);

  factory Hlc.parse(String s) {
    final t = s.split('-');
    return Hlc(int.parse(t[0]), int.parse(t[1]), t.sublist(2).join('-'));
  }

  static const null_ = Hlc(0, 0, '');

  final int millis;
  final int zaehler;
  final String geraet;

  @override
  int compareTo(Hlc other) {
    final o = other;
    if (millis != o.millis) return millis.compareTo(o.millis);
    if (zaehler != o.zaehler) return zaehler.compareTo(o.zaehler);
    return geraet.compareTo(o.geraet);
  }

  bool operator >(Hlc o) => compareTo(o) > 0;

  @override
  bool operator ==(Object other) => other is Hlc && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(millis, zaehler, geraet);

  @override
  String toString() =>
      '${millis.toString().padLeft(15, '0')}-'
      '${zaehler.toString().padLeft(5, '0')}-$geraet';
}

/// Die Uhr eines Geräts.
class HlcUhr {
  HlcUhr(this.geraet, this.wanduhr);

  final String geraet;

  /// Liefert die (möglicherweise falsch gehende) Geräte-Uhrzeit in ms.
  final int Function() wanduhr;
  Hlc _letzte = Hlc.null_;

  /// Für eine neue lokale Änderung.
  Hlc jetzt() {
    final w = wanduhr();
    _letzte = w > _letzte.millis
        ? Hlc(w, 0, geraet)
        : Hlc(_letzte.millis, _letzte.zaehler + 1, geraet);
    return _letzte;
  }

  /// Nach dem Empfang einer fremden Änderung: Uhr nachziehen.
  void empfangen(Hlc fremd) {
    final w = wanduhr();
    final m = math.max(w, math.max(_letzte.millis, fremd.millis));
    final z = m == _letzte.millis && m == fremd.millis
        ? math.max(_letzte.zaehler, fremd.zaehler) + 1
        : m == _letzte.millis
        ? _letzte.zaehler + 1
        : m == fremd.millis
        ? fremd.zaehler + 1
        : 0;
    _letzte = Hlc(m, z, geraet);
  }
}

// ---------------------------------------------------------------------------
// Änderungen
// ---------------------------------------------------------------------------

/// Eine einzelne Änderung an einem Feld.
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

/// Löschen ist nur ein Feld: Nichts wird endgültig gelöscht (Papierkorb).
const String feldGeloescht = '_geloescht';

// ---------------------------------------------------------------------------
// Ablage (später: Erry-Ordner im Google Drive)
// ---------------------------------------------------------------------------

/// Gemeinsame Ablage: pro Gerät eine fortlaufende Reihe von Bündel-Dateien.
/// Geräte schreiben nur in ihre eigene Reihe – so gibt es beim Hochladen
/// nie Konflikte.
abstract class Ablage {
  Future<void> buendelSchreiben(String geraet, int nummer, String inhalt);
  Future<Map<String, int>> buendelAnzahl();
  Future<String> buendelLesen(String geraet, int nummer);
}

/// Ablage im Speicher, für Tests.
class SpeicherAblage implements Ablage {
  final Map<String, List<String>> dateien = {};
  int schreibvorgaenge = 0;

  @override
  Future<void> buendelSchreiben(
    String geraet,
    int nummer,
    String inhalt,
  ) async {
    final reihe = dateien.putIfAbsent(geraet, () => []);
    assert(reihe.length == nummer, 'Bündel müssen lückenlos sein');
    reihe.add(inhalt);
    schreibvorgaenge++;
  }

  @override
  Future<Map<String, int>> buendelAnzahl() async => {
    for (final e in dateien.entries) e.key: e.value.length,
  };

  @override
  Future<String> buendelLesen(String geraet, int nummer) async =>
      dateien[geraet]![nummer];
}

// ---------------------------------------------------------------------------
// Gerät mit lokalem Stand
// ---------------------------------------------------------------------------

class _Wert {
  _Wert(this.wert, this.hlc);
  final Object? wert;
  final Hlc hlc;
}

class _Fassung {
  _Fassung(this.wert, this.hlc, this.basis);
  final Object? wert;
  final Hlc hlc;
  final Hlc basis;
}

class Geraet {
  Geraet(this.name, this.ablage, {int Function()? wanduhr})
    : uhr = HlcUhr(
        name,
        wanduhr ?? () => DateTime.now().millisecondsSinceEpoch,
      );

  final String name;
  final Ablage ablage;
  final HlcUhr uhr;

  /// Normale Felder: tabelle/id → feld → Wert (letzter gewinnt).
  final Map<String, Map<String, _Wert>> _felder = {};

  /// Text-Dokumente: alle bekannten Fassungen je Dokument.
  final Map<String, Map<String, _Fassung>> _fassungen = {};

  final List<Aenderung> _ausgang = [];
  final Map<String, int> _gelesen = {};
  int _eigeneBuendel = 0;

  String _schluessel(String tabelle, String id) => '$tabelle/$id';

  // ----- lokal ändern -----

  void setzen(String tabelle, String id, String feld, Object? wert) {
    final a = Aenderung(
      tabelle: tabelle,
      id: id,
      feld: feld,
      wert: wert,
      hlc: uhr.jetzt(),
    );
    _anwenden(a);
    _ausgang.add(a);
  }

  void loeschen(String tabelle, String id) =>
      setzen(tabelle, id, feldGeloescht, true);

  /// Text-Dokument speichern. [basis] ist die Fassung, die bearbeitet wurde.
  void dokumentSpeichern(String tabelle, String id, String text) {
    final a = Aenderung(
      tabelle: tabelle,
      id: id,
      feld: 'text',
      wert: text,
      hlc: uhr.jetzt(),
      basis: dokumentFassung(tabelle, id) ?? Hlc.null_,
    );
    _anwenden(a);
    _ausgang.add(a);
  }

  // ----- lesen -----

  Object? lesen(String tabelle, String id, String feld) =>
      _felder[_schluessel(tabelle, id)]?[feld]?.wert;

  /// Alle bekannten IDs einer Tabelle (auch gelöschte, siehe [feldGeloescht]).
  List<String> ids(String tabelle) => [
    for (final k in _felder.keys)
      if (k.startsWith('$tabelle/')) k.substring(tabelle.length + 1),
  ]..sort();

  /// Aktuelle (gewinnende) Fassung eines Text-Dokuments.
  String? dokument(String tabelle, String id) {
    final k = _koepfe(_schluessel(tabelle, id));
    return k.isEmpty ? null : k.first.wert as String?;
  }

  Hlc? dokumentFassung(String tabelle, String id) {
    final k = _koepfe(_schluessel(tabelle, id));
    return k.isEmpty ? null : k.first.hlc;
  }

  /// Konfliktkopien: Fassungen, die parallel entstanden und verloren haben.
  List<String> konfliktkopien(String tabelle, String id) => [
    for (final f in _koepfe(_schluessel(tabelle, id)).skip(1))
      f.wert! as String,
  ];

  /// „Köpfe“ = Fassungen, die keine andere weiterbearbeitet hat.
  /// Mehr als ein Kopf heißt: Konflikt. Sortiert, Gewinner zuerst.
  List<_Fassung> _koepfe(String schluessel) {
    final alle = _fassungen[schluessel];
    if (alle == null) return const [];
    final basen = {for (final f in alle.values) f.basis};
    return alle.values.where((f) => !basen.contains(f.hlc)).toList()
      ..sort((a, b) => b.hlc.compareTo(a.hlc));
  }

  /// Gesamter Stand als Text – zum Vergleichen zwischen Geräten.
  String get fingerabdruck {
    final teile = <String>[];
    for (final k in _felder.keys.toList()..sort()) {
      final felder = _felder[k]!;
      for (final f in felder.keys.toList()..sort()) {
        teile.add('$k.$f=${jsonEncode(felder[f]!.wert)}');
      }
    }
    for (final k in _fassungen.keys.toList()..sort()) {
      final koepfe = _koepfe(k);
      teile.add('$k#${koepfe.map((f) => '${f.hlc}:${f.wert}').join('|')}');
    }
    return teile.join('\n');
  }

  // ----- zusammenführen -----

  void _anwenden(Aenderung a) {
    final k = _schluessel(a.tabelle, a.id);
    if (a.istDokument) {
      _fassungen.putIfAbsent(k, () => {})[a.hlc.toString()] = _Fassung(
        a.wert,
        a.hlc,
        a.basis!,
      );
      return;
    }
    final felder = _felder.putIfAbsent(k, () => {});
    final alt = felder[a.feld];
    // Pro Feld gewinnt die neueste Änderung. Gleiche Änderung zweimal
    // einspielen ändert nichts (idempotent).
    if (alt == null || a.hlc > alt.hlc) {
      felder[a.feld] = _Wert(a.wert, a.hlc);
    }
  }

  // ----- mit der Ablage abgleichen -----

  /// Eigene Änderungen als ein Bündel hochladen.
  Future<void> hochladen() async {
    if (_ausgang.isEmpty) return;
    final inhalt = jsonEncode([for (final a in _ausgang) a.json]);
    await ablage.buendelSchreiben(name, _eigeneBuendel, inhalt);
    _eigeneBuendel++;
    _ausgang.clear();
  }

  /// Neue Bündel der anderen Geräte holen und einspielen.
  Future<int> abholen() async {
    var neu = 0;
    final anzahl = await ablage.buendelAnzahl();
    for (final e in anzahl.entries) {
      if (e.key == name) continue;
      final ab = _gelesen[e.key] ?? 0;
      for (var n = ab; n < e.value; n++) {
        final liste = jsonDecode(await ablage.buendelLesen(e.key, n)) as List;
        for (final j in liste) {
          final a = Aenderung.ausJson((j as Map).cast<String, Object?>());
          uhr.empfangen(a.hlc);
          _anwenden(a);
          neu++;
        }
      }
      _gelesen[e.key] = e.value;
    }
    return neu;
  }

  /// Beim Start (z. B. nach einem Neustart der App): den ganzen Stand aus
  /// der Ablage einlesen – auch die eigenen früheren Bündel – und mit der
  /// eigenen Nummerierung dort weitermachen, wo das Gerät aufgehört hat.
  Future<void> starten() async {
    final anzahl = await ablage.buendelAnzahl();
    _eigeneBuendel = anzahl[name] ?? 0;
    for (var n = 0; n < _eigeneBuendel; n++) {
      final liste = jsonDecode(await ablage.buendelLesen(name, n)) as List;
      for (final j in liste) {
        final a = Aenderung.ausJson((j as Map).cast<String, Object?>());
        uhr.empfangen(a.hlc);
        _anwenden(a);
      }
    }
    await abholen();
  }

  Future<void> abgleichen() async {
    await hochladen();
    await abholen();
  }
}
