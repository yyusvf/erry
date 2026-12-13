import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';

import 'szene.dart';

/// Die 8 Griffe zum Größe ändern, dazu Drehen (STIL.md, 9).
enum Griff {
  obenLinks(-1, -1),
  oben(0, -1),
  obenRechts(1, -1),
  rechts(1, 0),
  untenRechts(1, 1),
  unten(0, 1),
  untenLinks(-1, 1),
  links(-1, 0),

  /// Runder Griff über der Oberkante.
  drehen(0, -1),

  /// Endpunkte einer Linie.
  linienStart(-1, -1),
  linienEnde(1, 1);

  const Griff(this.fx, this.fy);

  /// Lage am Rahmen: −1 links/oben, 0 Mitte, 1 rechts/unten.
  final int fx;
  final int fy;

  bool get ecke => fx != 0 && fy != 0;
}

Offset _drehen(Offset v, double winkel) {
  final c = math.cos(winkel);
  final s = math.sin(winkel);
  return Offset(v.dx * c - v.dy * s, v.dx * s + v.dy * c);
}

/// Board-Punkt in das (ungedrehte) Koordinatensystem des Elements.
Offset inElement(BoardElement e, Offset p) =>
    e.mitte + _drehen(p - e.mitte, -e.drehung);

/// Punkt im Element-System zurück aufs Board.
Offset ausElement(BoardElement e, Offset p) =>
    e.mitte + _drehen(p - e.mitte, e.drehung);

/// Position eines Griffs auf dem Board (gedreht).
Offset griffPunkt(BoardElement e, Griff g) {
  final r = e.rechteck;
  if (g == Griff.linienStart) return r.topLeft;
  if (g == Griff.linienEnde) return r.bottomRight;
  final lokal = Offset(
    r.center.dx + g.fx * r.width / 2,
    r.center.dy + g.fy * r.height / 2,
  );
  return ausElement(e, lokal);
}

/// Neue Geometrie nach dem Ziehen eines Griffs eines einzelnen Elements.
/// [p] ist die Zeigerposition auf dem Board, [proportional] hält das
/// Seitenverhältnis (Umschalttaste). Die gegenüberliegende Seite bleibt
/// stehen, auch bei gedrehten Elementen.
Map<String, Object?> groesseAendern(
  BoardElement e,
  Griff g,
  Offset p, {
  bool proportional = false,
  double mindestens = 4,
}) {
  if (g == Griff.linienStart || g == Griff.linienEnde) {
    final r = e.rechteck;
    final start = g == Griff.linienStart ? p : r.topLeft;
    final ende = g == Griff.linienEnde ? p : r.bottomRight;
    return {
      'x': start.dx,
      'y': start.dy,
      'breite': ende.dx - start.dx,
      'hoehe': ende.dy - start.dy,
    };
  }
  final r = e.rechteck;
  final q = inElement(e, p);
  var links = r.left;
  var rechts = r.right;
  var oben = r.top;
  var unten = r.bottom;
  if (g.fx == -1) links = math.min(q.dx, rechts - mindestens);
  if (g.fx == 1) rechts = math.max(q.dx, links + mindestens);
  if (g.fy == -1) oben = math.min(q.dy, unten - mindestens);
  if (g.fy == 1) unten = math.max(q.dy, oben + mindestens);
  if (proportional && g.ecke && r.height > 0) {
    final verhaeltnis = r.width / r.height;
    final b = rechts - links;
    final h = unten - oben;
    if (b / h > verhaeltnis) {
      final neuH = b / verhaeltnis;
      g.fy == -1 ? oben = unten - neuH : unten = oben + neuH;
    } else {
      final neuB = h * verhaeltnis;
      g.fx == -1 ? links = rechts - neuB : rechts = links + neuB;
    }
  }
  // Im Element-System neu gemessen; die neue Mitte zurück aufs Board
  // drehen, damit die feste Seite an ihrem Platz bleibt.
  final neuLokal = Rect.fromLTRB(links, oben, rechts, unten);
  final neueMitte = ausElement(e, neuLokal.center);
  return {
    'x': neueMitte.dx - neuLokal.width / 2,
    'y': neueMitte.dy - neuLokal.height / 2,
    'breite': neuLokal.width,
    'hoehe': neuLokal.height,
  };
}

/// Neue Drehung beim Ziehen des Drehgriffs von [start] nach [p];
/// [einrasten] rastet in 15°-Schritten (Umschalttaste).
double neueDrehung(
  BoardElement e,
  Offset start,
  Offset p, {
  bool einrasten = false,
}) {
  final m = e.mitte;
  final a0 = math.atan2(start.dy - m.dy, start.dx - m.dx);
  final a1 = math.atan2(p.dy - m.dy, p.dx - m.dx);
  var w = e.drehung + (a1 - a0);
  if (einrasten) {
    const schritt = math.pi / 12;
    w = (w / schritt).round() * schritt;
  }
  // Auf −π … π halten.
  w = math.atan2(math.sin(w), math.cos(w));
  return w.abs() < 1e-9 ? 0 : w;
}

/// [e] um den Punkt [m] um [winkel] drehen (Gruppe drehen): die Mitte
/// wandert mit, die eigene Drehung wächst. Linien drehen ihre Endpunkte.
Map<String, Object?> umPunktDrehen(BoardElement e, Offset m, double winkel) {
  if (winkel == 0) return const {};
  if (e.istLinie) {
    final a = m + _drehen(e.rechteck.topLeft - m, winkel);
    final b = m + _drehen(e.rechteck.bottomRight - m, winkel);
    return {'x': a.dx, 'y': a.dy, 'breite': b.dx - a.dx, 'hoehe': b.dy - a.dy};
  }
  final mitte = m + _drehen(e.mitte - m, winkel);
  var w = e.drehung + winkel;
  w = math.atan2(math.sin(w), math.cos(w));
  return {
    'x': mitte.dx - e.breite / 2,
    'y': mitte.dy - e.hoehe / 2,
    'drehung': w.abs() < 1e-9 ? 0.0 : w,
  };
}

/// Umriss einer Auswahl (für Mehrfachauswahl und Lasso).
Rect? umrissVon(Iterable<BoardElement> elemente) {
  Rect? r;
  for (final e in elemente) {
    final u = e.umriss;
    r = r == null ? u : r.expandToInclude(u);
  }
  return r;
}

/// Größe einer Mehrfachauswahl ändern: Alle Elemente werden relativ zum
/// gemeinsamen Umriss skaliert (Drehungen bleiben).
Map<String, Map<String, Object?>> gruppeSkalieren(
  List<BoardElement> elemente,
  Griff g,
  Offset p, {
  bool proportional = false,
}) {
  final alt = umrissVon(elemente)!;
  var links = alt.left;
  var rechts = alt.right;
  var oben = alt.top;
  var unten = alt.bottom;
  if (g.fx == -1) links = math.min(p.dx, rechts - 4);
  if (g.fx == 1) rechts = math.max(p.dx, links + 4);
  if (g.fy == -1) oben = math.min(p.dy, unten - 4);
  if (g.fy == 1) unten = math.max(p.dy, oben + 4);
  var sx = (rechts - links) / alt.width;
  var sy = (unten - oben) / alt.height;
  if (proportional || g.ecke) {
    // Bei Gruppen über die Ecke immer proportional, sonst verzerren
    // gedrehte Elemente.
    final s = g.ecke ? math.max(sx, sy) : (g.fx != 0 ? sx : sy);
    sx = s;
    sy = s;
  }
  final anker = Offset(
    g.fx == -1 ? alt.right : alt.left,
    g.fy == -1 ? alt.bottom : alt.top,
  );
  return {
    for (final e in elemente)
      e.id: {
        'x': anker.dx + (e.x - anker.dx) * sx,
        'y': anker.dy + (e.y - anker.dy) * sy,
        'breite': e.breite * sx,
        'hoehe': e.hoehe * sy,
      },
  };
}
