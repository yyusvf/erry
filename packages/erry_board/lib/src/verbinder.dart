import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/painting.dart';

import 'element_stil.dart';
import 'szene.dart';

/// Pfeile und Verbinder (PHASE-4.md, Schritt 7).
///
/// Eine Linie speichert Anfang (x, y) und Ende (x + breite, y + hoehe).
/// Hängt ein Ende an einem Element (`von`/`bis` im Stil), berechnet die
/// Szene seine Lage bei jedem Stand neu: Der Verbinder wandert mit, ohne
/// dass die Linie beim Verschieben umgeschrieben wird. Fehlt das Element
/// (gelöscht, andere Seite), bleibt die gespeicherte Lage.
abstract final class Verbinder {
  static bool istVerbunden(BoardElement e) =>
      e.istLinie &&
      (e.stil[ElementStil.von] != null || e.stil[ElementStil.bis] != null);

  /// Wo ein bei [p] losgelassenes Ende an [r] hängt: an einer Kantenmitte,
  /// wenn es nah daran liegt, sonst an der Mitte.
  static String ankerFuer(Rect r, Offset p) {
    final kanten = {
      'links': r.centerLeft,
      'rechts': r.centerRight,
      'oben': r.topCenter,
      'unten': r.bottomCenter,
    };
    final naechste = kanten.entries.reduce(
      (a, b) => (a.value - p).distance <= (b.value - p).distance ? a : b,
    );
    final fang = r.shortestSide * ErryBoard.verbinderKante;
    return (naechste.value - p).distance < fang ? naechste.key : 'mitte';
  }

  /// Punkt, an dem die Linie [r] berührt: eine Kantenmitte, oder (Mitte)
  /// die Kante in Richtung [gegen].
  static Offset ankerPunkt(Rect r, String anker, Offset gegen) =>
      switch (anker) {
        'links' => r.centerLeft,
        'rechts' => r.centerRight,
        'oben' => r.topCenter,
        'unten' => r.bottomCenter,
        _ => _randRichtung(r, gegen),
      };

  static Offset _randRichtung(Rect r, Offset gegen) {
    final m = r.center;
    final d = gegen - m;
    if (d == Offset.zero || r.contains(gegen)) return m;
    final tx = d.dx == 0 ? double.infinity : (r.width / 2) / d.dx.abs();
    final ty = d.dy == 0 ? double.infinity : (r.height / 2) / d.dy.abs();
    return m + d * math.min(tx, ty);
  }

  /// Element, an das ein Ende bei [p] andocken würde: das oberste
  /// erreichbare, das keine Linie, Gruppe, Ebene oder Rahmen ist.
  static BoardElement? zielAm(Szene s, Offset p, {required String ohne}) {
    final kandidaten = s.sichtbar(Rect.fromCircle(center: p, radius: 1));
    for (final e in kandidaten.reversed) {
      if (e.id == ohne ||
          e.istLinie ||
          e.istGruppe ||
          e.istRahmen ||
          e.istEbene ||
          !s.erreichbar(e.id) ||
          !e.enthaelt(p)) {
        continue;
      }
      return e;
    }
    return null;
  }

  /// Stil-Felder (mit „s.“) für das Ende [anfang] (sonst das Ende) einer
  /// Linie, das bei [p] liegt: angedockt oder gelöst.
  static Map<String, Object?> andocken(
    Szene s,
    BoardElement linie,
    Offset p, {
    required bool anfang,
  }) {
    final ziel = zielAm(s, p, ohne: linie.id);
    final id = anfang ? ElementStil.von : ElementStil.bis;
    final anker = anfang ? ElementStil.vonAnker : ElementStil.bisAnker;
    return {
      's.$id': ziel?.id,
      's.$anker': ziel == null ? null : ankerFuer(ziel.umriss, p),
    };
  }

  /// Verbundene Linien an ihre Elemente hängen.
  static List<BoardElement> anwenden(List<BoardElement> liste) {
    if (!liste.any(istVerbunden)) return liste;
    final nachId = {for (final e in liste) e.id: e};
    return [
      for (final e in liste)
        if (istVerbunden(e)) _gehaengt(e, nachId) else e,
    ];
  }

  static BoardElement _gehaengt(
    BoardElement e,
    Map<String, BoardElement> nachId,
  ) {
    final r = e.rechteck;
    final a = nachId[e.stil[ElementStil.von]];
    final b = nachId[e.stil[ElementStil.bis]];
    if (a == null && b == null) return e;
    // Bezugspunkte: die Mitte des verbundenen Elements, sonst das freie Ende.
    final aRef = a?.umriss.center ?? r.topLeft;
    final bRef = b?.umriss.center ?? r.bottomRight;
    final start = a == null
        ? r.topLeft
        : ankerPunkt(
            a.umriss,
            e.stil[ElementStil.vonAnker] as String? ?? 'mitte',
            bRef,
          );
    final ende = b == null
        ? r.bottomRight
        : ankerPunkt(
            b.umriss,
            e.stil[ElementStil.bisAnker] as String? ?? 'mitte',
            aRef,
          );
    return BoardElement.ausFeldern(e.id, {
      ...e.felder,
      'x': start.dx,
      'y': start.dy,
      'breite': ende.dx - start.dx,
      'hoehe': ende.dy - start.dy,
      'drehung': 0.0,
    });
  }

  /// Punkte des Linienzugs: gerade zwei, rechtwinklig mit Knick in der
  /// Mitte.
  static List<Offset> punkte(BoardElement e) {
    final r = e.rechteck;
    final a = r.topLeft;
    final b = r.bottomRight;
    if (ElementStil.verlaufVon(e) != 'winkel' || a.dx == b.dx || a.dy == b.dy) {
      return [a, b];
    }
    final anker = e.stil[ElementStil.vonAnker] as String?;
    final waagrecht = switch (anker) {
      'links' || 'rechts' => true,
      'oben' || 'unten' => false,
      _ => (b.dx - a.dx).abs() >= (b.dy - a.dy).abs(),
    };
    if (waagrecht) {
      final mx = (a.dx + b.dx) / 2;
      return [a, Offset(mx, a.dy), Offset(mx, b.dy), b];
    }
    final my = (a.dy + b.dy) / 2;
    return [a, Offset(a.dx, my), Offset(b.dx, my), b];
  }

  /// Kürzester Abstand von [p] zum Linienzug.
  static double abstand(BoardElement e, Offset p) {
    final pk = punkte(e);
    var best = double.infinity;
    for (var i = 0; i + 1 < pk.length; i++) {
      best = math.min(best, _zurStrecke(p, pk[i], pk[i + 1]));
    }
    return best;
  }

  static double _zurStrecke(Offset p, Offset a, Offset b) {
    final d = b - a;
    final l2 = d.dx * d.dx + d.dy * d.dy;
    if (l2 == 0) return (p - a).distance;
    final t = (((p - a).dx * d.dx + (p - a).dy * d.dy) / l2).clamp(0.0, 1.0);
    return (p - (a + d * t)).distance;
  }

  /// Zeichnet die Enden einer Linie und liefert den Linienzug, gekürzt
  /// unter Pfeilspitzen (damit die Linie nicht durch die Spitze sticht).
  static List<Offset> endenMalen(
    Canvas c,
    BoardElement e,
    double staerke,
    Color farbe,
  ) {
    final pk = [...punkte(e)];
    if (pk.length < 2) return pk;
    final laenge = math.max(
      staerke * ErryBoard.pfeilFaktor,
      ErryBoard.pfeilMin,
    );
    final fuellen = Paint()..color = farbe;
    final strich = Paint()
      ..color = farbe
      ..strokeWidth = staerke
      ..style = PaintingStyle.stroke;
    void ende(String art, int i, int nachbar) {
      final p = pk[i];
      final d = p - pk[nachbar];
      if (d.distance == 0 || art == 'keins') return;
      final richtung = d / d.distance;
      final quer = Offset(-richtung.dy, richtung.dx);
      switch (art) {
        case 'pfeil':
          final basis = p - richtung * laenge;
          final halb = laenge * ErryBoard.pfeilBreite / 2;
          c.drawPath(
            Path()
              ..moveTo(p.dx, p.dy)
              ..lineTo((basis + quer * halb).dx, (basis + quer * halb).dy)
              ..lineTo((basis - quer * halb).dx, (basis - quer * halb).dy)
              ..close(),
            fuellen,
          );
          // Linie endet unter der Spitze, nicht über das Segment hinaus.
          final rest = d.distance;
          pk[i] = p - richtung * math.min(laenge * 0.6, rest);
        case 'punkt':
          c.drawCircle(
            p,
            math.max(staerke * ErryBoard.endPunktFaktor, ErryBoard.endPunktMin),
            fuellen,
          );
        case 'strich':
          final halb = laenge * ErryBoard.pfeilBreite / 2;
          c.drawLine(p + quer * halb, p - quer * halb, strich);
      }
    }

    ende(ElementStil.anfangVon(e), 0, 1);
    ende(ElementStil.endeVon(e), pk.length - 1, pk.length - 2);
    return pk;
  }
}
