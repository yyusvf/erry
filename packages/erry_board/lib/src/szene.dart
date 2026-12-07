import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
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
  final RasterIndex _index = RasterIndex();
  final Map<String, BoardElement> _elemente = {};
  final Map<String, int> _rang = {};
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
    final liste = _vorschau.isEmpty
        ? _basis
        : [for (final e in _basis) _vorschau[e.id] ?? e];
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

  /// Sichtbare Elemente in Zeichenreihenfolge.
  List<BoardElement> sichtbar(Rect bereich) {
    final ids = _index.suchen(bereich).toList()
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

  /// Elemente, deren Umriss ganz in [bereich] liegt (Lasso).
  List<BoardElement> innerhalb(Rect bereich) => [
    for (final id in _index.suchen(bereich))
      if (_rechteckEnthaelt(bereich, _elemente[id]!.umriss)) _elemente[id]!,
  ];

  static bool _rechteckEnthaelt(Rect a, Rect b) =>
      a.left <= b.left &&
      a.top <= b.top &&
      a.right >= b.right &&
      a.bottom >= b.bottom;

  /// Oberster und unterster Reihenfolge-Schlüssel.
  String? get obersterSchluessel => _reihe.lastOrNull?.reihenfolge;
  String? get untersterSchluessel => _reihe.firstOrNull?.reihenfolge;

  /// Umriss aller Elemente (für „Alles zeigen“), oder null.
  Rect? get gesamt {
    if (_reihe.isEmpty) return null;
    return _reihe.map((e) => e.umriss).reduce((a, b) => a.expandToInclude(b));
  }
}
