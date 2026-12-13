import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'index.dart';

/// Geometrie eines Elements.
extension ElementGeometrie on BoardElement {
  Rect get rechteck => Rect.fromLTWH(x, y, breite, hoehe);
  Offset get mitte => rechteck.center;

  /// Linie von (x, y) nach (x + breite, y + hoehe); Breite und Höhe dürfen
  /// dort negativ sein.
  bool get istLinie => art == ElementArt.form && inhalt == 'linie';

  /// Unsichtbare Gruppe: hält ihre Elemente zusammen (PHASE-4.md, 2).
  bool get istGruppe => art == ElementArt.gruppe;

  /// Rahmen in Papierformat (PHASE-4.md, 3).
  bool get istRahmen => art == ElementArt.rahmen;

  /// Ebene des Boards (PHASE-4.md, 5): kein Element zum Zeichnen.
  bool get istEbene => art == ElementArt.ebene;

  /// Papierformat aus der Größe („A4“ … „A0“), sonst null (frei).
  String? get papierFormat {
    for (final MapEntry(:key, :value) in ErryBoard.papierFormate.entries) {
      final b = breite.abs();
      final h = hoehe.abs();
      bool gleich(double a, double b) => (a - b).abs() < 0.5;
      if ((gleich(b, value.width) && gleich(h, value.height)) ||
          (gleich(b, value.height) && gleich(h, value.width))) {
        return key;
      }
    }
    return null;
  }

  /// Umriss, der auch das gedrehte Element umschließt.
  Rect get umriss {
    final r = Rect.fromPoints(rechteck.topLeft, rechteck.bottomRight);
    if (drehung == 0) return r;
    final c = math.cos(drehung).abs();
    final s = math.sin(drehung).abs();
    final b = r.width * c + r.height * s;
    final h = r.width * s + r.height * c;
    return Rect.fromCenter(center: r.center, width: b, height: h);
  }

  /// Liegt der Board-Punkt [p] auf dem Element (Drehung berücksichtigt)?
  /// [toleranz] in Board-Einheiten, z. B. für dünne Linien.
  bool enthaelt(Offset p, {double toleranz = 0}) {
    if (istLinie) return _abstandZurLinie(p) <= math.max(toleranz, 3);
    var q = p;
    if (drehung != 0) {
      final m = mitte;
      final d = p - m;
      final c = math.cos(-drehung);
      final s = math.sin(-drehung);
      q = m + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
    }
    return Rect.fromPoints(
      rechteck.topLeft,
      rechteck.bottomRight,
    ).inflate(toleranz).contains(q);
  }

  double _abstandZurLinie(Offset p) {
    final a = rechteck.topLeft;
    final b = rechteck.bottomRight;
    final d = b - a;
    final l2 = d.dx * d.dx + d.dy * d.dy;
    if (l2 == 0) return (p - a).distance;
    final t = (((p - a).dx * d.dx + (p - a).dy * d.dy) / l2).clamp(0.0, 1.0);
    return (p - (a + d * t)).distance;
  }
}

/// Alle Elemente eines Boards mit Index und Reihenfolge. Wird bei jeder
/// Änderung aus der Datenbank nur dort aktualisiert, wo sich etwas tat.
/// Meldet jede Änderung, damit die Maler auch während des Ziehens neu
/// zeichnen (sonst springt ein Element erst beim Loslassen).
class Szene with ChangeNotifier {
  /// [seiteId]: Seite des Boards (für die Grundebene, auch solange es noch
  /// leer ist).
  Szene({String? seiteId}) : _seite = seiteId;

  final RasterIndex _index = RasterIndex();
  final Map<String, BoardElement> _elemente = {};
  final Map<String, int> _rang = {};

  /// Elemente je Gruppe (über das Feld „gehört zu“).
  final Map<String, List<String>> _kinder = {};

  /// Rahmen, in dem ein Element (auch über Gruppen) liegt.
  final Map<String, String> _imRahmen = {};

  /// Ebenen von unten nach oben (mindestens die Grundebene).
  List<BoardElement> _ebenen = const [];
  List<BoardElement> get ebenen =>
      _ebenen.isEmpty && _seite != null ? [_grundebeneLeer(_seite!)] : _ebenen;

  static BoardElement _grundebeneLeer(String seite) => BoardElement(
    id: grundebene(seite),
    seiteId: seite,
    art: ElementArt.ebene,
    x: 0,
    y: 0,
    breite: 0,
    hoehe: 0,
    reihenfolge: '',
    inhalt: 'Ebene 1',
  );

  /// Elemente in ausgeblendeten oder gesperrten Ebenen.
  final Set<String> _ausgeblendet = {};
  final Set<String> _unerreichbar = {};

  /// Benannte Stile (PHASE-4.md, 6): Elemente mit `stilId` zeigen die
  /// Werte des Stils, ihr eigener Stil gilt als Abweichung darüber.
  Map<String, BenannterStil> _stile = const {};
  Map<String, BenannterStil> get stile => _stile;
  set stile(Map<String, BenannterStil> neu) {
    _stile = neu;
    _anwenden();
  }

  /// Eigene Werte von [id], die vom benannten Stil abweichen.
  Map<String, Object?> abweichungen(String id) {
    final e = gespeichert(id);
    final st = _stile[e?.stilId];
    if (e == null || st == null) return const {};
    return {
      for (final x in e.stil.entries)
        if (st.stil.containsKey(x.key) && st.stil[x.key] != x.value)
          x.key: x.value,
    };
  }

  BoardElement _mitStil(BoardElement e) {
    final st = _stile[e.stilId];
    if (st == null) return e;
    return BoardElement.ausFeldern(e.id, {
      ...e.felder,
      for (final x in st.stil.entries)
        if (!e.stil.containsKey(x.key)) 's.${x.key}': x.value,
    });
  }

  /// Seite dieser Szene (für die Kennung der Grundebene).
  String? _seite;

  /// Kennung der Grundebene einer Seite. Elemente ohne Ebene liegen in
  /// ihr; sie entsteht als Element erst, wenn man sie ändert. Die Kennung
  /// ist fest, damit zwei Geräte dieselbe anlegen.
  static String grundebene(String seiteId) => '$seiteId:ebene';

  /// Ebene, in der [e] liegt.
  String ebeneVon(BoardElement e) {
    final id = e.ebene;
    if (id != null && _ebenen.any((x) => x.id == id)) return id;
    return grundebene(_seite ?? e.seiteId);
  }

  /// Ist das Element zu sehen (Ebene eingeblendet)?
  bool sichtbarIst(String id) => !_ausgeblendet.contains(id);

  /// Lässt sich das Element anklicken (Ebene sichtbar und nicht gesperrt)?
  bool erreichbar(String id) => !_unerreichbar.contains(id);

  /// Deckkraft der Ebene [id].
  double ebenenDeckkraft(String id) {
    final e = _ebenen.where((x) => x.id == id).firstOrNull;
    return ((e?.stil['deckkraft'] as num?)?.toDouble() ?? 1).clamp(0, 1);
  }

  List<BoardElement> _reihe = const [];

  /// Stand aus der Datenbank.
  List<BoardElement> _basis = const [];

  /// Live-Vorschau beim Ziehen: ersetzt Elemente, bis losgelassen wird.
  Map<String, BoardElement> _vorschau = const {};

  /// Erhöht sich bei jeder Änderung (für Zwischenspeicher der Zeichnung).
  int stand = 0;

  List<BoardElement> get elemente => _reihe;
  BoardElement? element(String id) => _elemente[id];
  bool get leer => _reihe.isEmpty;

  /// Übernimmt die neue Liste aus der Datenbank (von unten nach oben
  /// sortiert). Eine laufende Vorschau bleibt obenauf.
  void aktualisieren(List<BoardElement> liste) {
    _basis = liste;
    if (_halten) {
      _halten = false;
      _vorschau = const {};
    }
    _anwenden();
  }

  /// Zeigt [elemente] statt der gespeicherten Fassung (beim Ziehen).
  void vorschau(Iterable<BoardElement> elemente) {
    _vorschau = {for (final e in elemente) e.id: e};
    _anwenden();
  }

  void vorschauEnde() {
    _halten = false;
    if (_vorschau.isEmpty) return;
    _vorschau = const {};
    _anwenden();
  }

  /// Vorschau stehen lassen, bis der nächste Stand aus der Datenbank kommt
  /// (sonst springt ein losgelassenes Element kurz zurück).
  void vorschauBisZumNaechstenStand() => _halten = true;
  bool _halten = false;

  void _anwenden() {
    var liste = _vorschau.isEmpty
        ? _basis
        : [for (final e in _basis) _vorschau[e.id] ?? e];
    if (_stile.isNotEmpty) {
      liste = [for (final e in liste) e.stilId == null ? e : _mitStil(e)];
    }
    liste = _ebenenOrdnen(liste);
    _kinder.clear();
    for (final e in liste) {
      final g = e.eltern;
      if (g != null) (_kinder[g] ??= []).add(e.id);
    }
    if (_kinder.isNotEmpty) liste = _gruppenUmriss(liste);
    liste = _rahmenOrdnen(liste);
    final neu = {for (final e in liste) e.id: e};
    for (final id in _elemente.keys.toList()) {
      if (!neu.containsKey(id)) {
        _elemente.remove(id);
        _index.entfernen(id);
      }
    }
    for (final e in liste) {
      _elemente[e.id] = e;
      // Linien haben keine Fläche: etwas Umriss, damit sie gefunden werden.
      _index.setzen(e.id, e.umriss.inflate(1));
    }
    _reihe = List.unmodifiable(liste);
    _rang
      ..clear()
      ..addAll({for (final (i, e) in liste.indexed) e.id: i});
    stand++;
    notifyListeners();
  }

  /// Gruppen messen sich an ihren Elementen: Ihr Rechteck ist immer der
  /// gemeinsame Umriss (ungedreht), auch wenn ein Element darin bewegt wurde.
  List<BoardElement> _gruppenUmriss(List<BoardElement> liste) {
    final nachId = {for (final e in liste) e.id: e};
    final fertig = <String, BoardElement>{};
    BoardElement messen(BoardElement g, Set<String> unterwegs) {
      final schon = fertig[g.id];
      if (schon != null) return schon;
      final kinder = _kinder[g.id];
      if (!g.istGruppe || kinder == null || !unterwegs.add(g.id)) return g;
      Rect? r;
      for (final id in kinder) {
        final k = nachId[id];
        if (k == null) continue;
        final u = messen(k, unterwegs).umriss;
        r = r == null ? u : r.expandToInclude(u);
      }
      final neu = r == null
          ? g
          : BoardElement.ausFeldern(g.id, {
              ...g.felder,
              'x': r.left,
              'y': r.top,
              'breite': r.width,
              'hoehe': r.height,
              'drehung': 0.0,
            });
      return fertig[g.id] = neu;
    }

    return [for (final e in liste) e.istGruppe ? messen(e, {}) : e];
  }

  /// Ebenen herausnehmen und die Elemente nach Ebene ordnen (innerhalb
  /// einer Ebene bleibt ihre Reihenfolge).
  List<BoardElement> _ebenenOrdnen(List<BoardElement> liste) {
    _seite = liste.firstOrNull?.seiteId ?? _seite;
    final ebenen = [
      for (final e in liste)
        if (e.istEbene) e,
    ];
    final grund = _seite == null ? null : grundebene(_seite!);
    if (grund != null && !ebenen.any((e) => e.id == grund)) {
      ebenen.add(_grundebeneLeer(_seite!));
    }
    ebenen.sort((a, b) => a.reihenfolge.compareTo(b.reihenfolge));
    _ebenen = List.unmodifiable(ebenen);
    _ausgeblendet.clear();
    _unerreichbar.clear();
    if (ebenen.length < 2 &&
        ebenen.every(
          (e) => e.stil['sichtbar'] != false && e.stil['gesperrt'] != true,
        )) {
      return [
        for (final e in liste)
          if (!e.istEbene) e,
      ];
    }
    final rang = {for (final (i, e) in ebenen.indexed) e.id: i};
    final verborgen = {
      for (final e in ebenen)
        if (e.stil['sichtbar'] == false) e.id,
    };
    final gesperrt = {
      for (final e in ebenen)
        if (e.stil['gesperrt'] == true) e.id,
    };
    final teile = <(int, int, BoardElement)>[];
    for (final (i, e) in liste.indexed) {
      if (e.istEbene) continue;
      final ebene = ebeneVon(e);
      if (verborgen.contains(ebene)) {
        _ausgeblendet.add(e.id);
        _unerreichbar.add(e.id);
      } else if (gesperrt.contains(ebene)) {
        _unerreichbar.add(e.id);
      }
      teile.add((rang[ebene] ?? 0, i, e));
    }
    teile.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    return [for (final t in teile) t.$3];
  }

  /// Rahmen zuerst, ihr Inhalt direkt darüber (sonst läge ein Teil mit
  /// älterem Schlüssel unter seinem Rahmen und wäre nicht zu sehen und
  /// nicht zu treffen).
  List<BoardElement> _rahmenOrdnen(List<BoardElement> liste) {
    _imRahmen.clear();
    final nachId = {for (final e in liste) e.id: e};
    for (final e in liste) {
      var g = e.eltern;
      final gesehen = <String>{};
      while (g != null && gesehen.add(g)) {
        final eltern = nachId[g];
        if (eltern == null) break;
        if (eltern.istRahmen) {
          _imRahmen[e.id] = g;
          break;
        }
        g = eltern.eltern;
      }
    }
    if (_imRahmen.isEmpty) return liste;
    final inhalt = <String, List<BoardElement>>{};
    for (final e in liste) {
      if (_imRahmen[e.id] case final r?) (inhalt[r] ??= []).add(e);
    }
    return [
      for (final e in liste)
        if (!_imRahmen.containsKey(e.id)) ...[e, ...?inhalt[e.id]],
    ];
  }

  /// Rahmen, in dem [id] liegt (auch in einer Gruppe darin), oder null.
  String? rahmenVon(String id) => _imRahmen[id];

  /// Oberster Rahmen unter dem Board-Punkt [p], ohne [ohne].
  BoardElement? rahmenAm(Offset p, {Set<String> ohne = const {}}) {
    BoardElement? bester;
    var rang = -1;
    for (final id in _index.suchen(Rect.fromCircle(center: p, radius: 1))) {
      final e = _elemente[id]!;
      if (!e.istRahmen || ohne.contains(id)) continue;
      if (_rang[id]! > rang && e.rechteck.contains(p)) {
        bester = e;
        rang = _rang[id]!;
      }
    }
    return bester;
  }

  /// Direkte Elemente einer Gruppe.
  List<String> kinderVon(String id) => _kinder[id] ?? const [];

  /// [ids] samt allem, was (auch verschachtelt) in ihren Gruppen liegt.
  Set<String> mitKindern(Iterable<String> ids) {
    final alle = <String>{};
    void dazu(String id) {
      if (!alle.add(id)) return;
      for (final k in kinderVon(id)) {
        dazu(k);
      }
    }

    ids.forEach(dazu);
    return alle;
  }

  /// [ids], Gruppen darin aufgelöst in ihre Teile (Rahmen bleiben ganz).
  /// [mitGruppen]: die Gruppen selbst auch.
  Set<String> teile(Iterable<String> ids, {bool mitGruppen = false}) {
    final alle = <String>{};
    void dazu(String id) {
      final e = _elemente[id];
      if (e == null || alle.contains(id)) return;
      if (!e.istGruppe || mitGruppen) alle.add(id);
      if (e.istGruppe) kinderVon(id).forEach(dazu);
    }

    ids.forEach(dazu);
    return alle;
  }

  /// Was ein Klick auf [id] auswählt: die äußerste Gruppe darüber, oder
  /// innerhalb der betretenen Gruppe [innen] deren direktes Element.
  String waehlbar(String id, {String? innen}) {
    var aktuell = id;
    final gesehen = <String>{};
    while (gesehen.add(aktuell)) {
      final g = _elemente[aktuell]?.eltern;
      // Nur Gruppen fassen zusammen; Rahmen-Inhalt bleibt einzeln wählbar.
      if (g == null || g == innen || !(_elemente[g]?.istGruppe ?? false)) {
        break;
      }
      aktuell = g;
    }
    return aktuell;
  }

  /// Liegt [id] (auch verschachtelt) in der Gruppe [gruppe]?
  bool liegtIn(String id, String gruppe) {
    var g = _elemente[id]?.eltern;
    final gesehen = <String>{};
    while (g != null && gesehen.add(g)) {
      if (g == gruppe) return true;
      g = _elemente[g]?.eltern;
    }
    return false;
  }

  /// Sichtbare Elemente in Zeichenreihenfolge (ohne ausgeblendete Ebenen).
  List<BoardElement> sichtbar(Rect bereich) {
    final ids =
        _index
            .suchen(bereich)
            .where((id) => !_ausgeblendet.contains(id))
            .toList()
          ..sort((a, b) => _rang[a]!.compareTo(_rang[b]!));
    return [for (final id in ids) _elemente[id]!];
  }

  /// Oberstes Element unter dem Board-Punkt [p].
  BoardElement? amPunkt(Offset p, {double toleranz = 0}) {
    BoardElement? bestes;
    var rang = -1;
    for (final id in _index.suchen(
      Rect.fromCircle(center: p, radius: toleranz + 1),
    )) {
      final e = _elemente[id]!;
      if (e.istGruppe || _unerreichbar.contains(id)) continue;
      if (_rang[id]! > rang && e.enthaelt(p, toleranz: toleranz)) {
        bestes = e;
        rang = _rang[id]!;
      }
    }
    return bestes;
  }

  /// Gespeicherte Fassung eines Elements (ohne Vorschau).
  BoardElement? gespeichert(String id) =>
      _basis.where((e) => e.id == id).firstOrNull;

  /// Elemente, deren Umriss ganz in [bereich] liegt (Lasso). Gruppen
  /// zählen als Ganzes; in der betretenen Gruppe [innen] ihre Elemente.
  List<BoardElement> innerhalb(Rect bereich, {String? innen}) {
    final ids = <String>{
      for (final id in _index.suchen(bereich))
        if (!_elemente[id]!.istGruppe && !_unerreichbar.contains(id))
          waehlbar(id, innen: innen),
    };
    return [
      for (final id in ids)
        if (_elemente[id] case final e?
            when _rechteckEnthaelt(bereich, e.umriss))
          e,
    ];
  }

  static bool _rechteckEnthaelt(Rect a, Rect b) =>
      a.left <= b.left &&
      a.top <= b.top &&
      a.right >= b.right &&
      a.bottom >= b.bottom;

  /// Oberster und unterster Reihenfolge-Schlüssel.
  String? get obersterSchluessel => _reihe.isEmpty
      ? null
      : _reihe
            .map((e) => e.reihenfolge)
            .reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
  String? get untersterSchluessel => _reihe.isEmpty
      ? null
      : _reihe
            .map((e) => e.reihenfolge)
            .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);

  /// Umriss aller Elemente (für „Alles zeigen“), oder null.
  Rect? get gesamt {
    if (_reihe.isEmpty) return null;
    return _reihe.map((e) => e.umriss).reduce((a, b) => a.expandToInclude(b));
  }
}
