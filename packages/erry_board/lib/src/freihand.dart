import 'dart:math' as math;
import 'dart:ui';

import 'package:erry_core/erry_core.dart';

import 'element_stil.dart';
import 'szene.dart';

/// Freihand-Striche (PHASE-4.md, Schritt 8).
abstract final class Freihand {
  /// Punkte des Strichs auf dem Board.
  static List<Offset> punkte(BoardElement e) {
    final w = e.stil[ElementStil.punkte];
    if (w is! List) return const [];
    final r = e.rechteck;
    return [
      for (var i = 0; i + 1 < w.length; i += 2)
        Offset(
          r.left + (w[i] as num).toDouble() * r.width,
          r.top + (w[i + 1] as num).toDouble() * r.height,
        ),
    ];
  }

  /// Rechteck und Punkte (relativ dazu) für einen gezeichneten Strich.
  /// Der Strich wird vereinfacht: Abweichung höchstens [toleranz].
  static (Rect, List<double>) aus(List<Offset> welt, double toleranz) {
    final p = vereinfachen(welt, toleranz);
    var r = Rect.fromPoints(p.first, p.first);
    for (final q in p) {
      r = r.expandToInclude(Rect.fromPoints(q, q));
    }
    // Gerade Striche haben sonst keine Breite oder Höhe.
    if (r.width < 1) {
      r = Rect.fromCenter(center: r.center, width: 1, height: r.height);
    }
    if (r.height < 1) {
      r = Rect.fromCenter(center: r.center, width: r.width, height: 1);
    }
    double rund(double v) => (v * 10000).roundToDouble() / 10000;
    return (
      r,
      [
        for (final q in p) ...[
          rund((q.dx - r.left) / r.width),
          rund((q.dy - r.top) / r.height),
        ],
      ],
    );
  }

  /// Ramer-Douglas-Peucker: lässt Punkte weg, die weniger als [toleranz]
  /// von der Verbindung ihrer Nachbarn abweichen.
  static List<Offset> vereinfachen(List<Offset> p, double toleranz) {
    if (p.length < 3) return p;
    final behalten = List<bool>.filled(p.length, false)
      ..[0] = true
      ..[p.length - 1] = true;
    final stapel = [(0, p.length - 1)];
    while (stapel.isNotEmpty) {
      final (a, b) = stapel.removeLast();
      var weit = 0.0;
      var index = -1;
      for (var i = a + 1; i < b; i++) {
        final d = _zurStrecke(p[i], p[a], p[b]);
        if (d > weit) {
          weit = d;
          index = i;
        }
      }
      if (index >= 0 && weit > toleranz) {
        behalten[index] = true;
        stapel
          ..add((a, index))
          ..add((index, b));
      }
    }
    return [
      for (var i = 0; i < p.length; i++)
        if (behalten[i]) p[i],
    ];
  }

  /// Weiche Kurve durch die Mittelpunkte der Strecken.
  static Path pfad(List<Offset> p) {
    final pfad = Path();
    if (p.isEmpty) return pfad;
    pfad.moveTo(p.first.dx, p.first.dy);
    if (p.length == 1) {
      // Ein Tupfer: winzige Strecke, damit runde Enden einen Punkt zeigen.
      return pfad..lineTo(p.first.dx + 0.01, p.first.dy);
    }
    if (p.length == 2) return pfad..lineTo(p.last.dx, p.last.dy);
    for (var i = 1; i < p.length - 1; i++) {
      final m = (p[i] + p[i + 1]) / 2;
      pfad.quadraticBezierTo(p[i].dx, p[i].dy, m.dx, m.dy);
    }
    return pfad..lineTo(p.last.dx, p.last.dy);
  }

  /// Abstand von [q] zum Strich (ohne seine Stärke).
  static double abstand(BoardElement e, Offset q) {
    final p = punkte(e);
    if (p.isEmpty) return double.infinity;
    if (p.length == 1) return (q - p.first).distance;
    var best = double.infinity;
    for (var i = 0; i + 1 < p.length; i++) {
      best = math.min(best, _zurStrecke(q, p[i], p[i + 1]));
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

  /// Halbe Strichstärke, damit Treffer auch am Rand des Strichs zählen.
  static double halbeStaerke(BoardElement e) =>
      ElementStil.rahmenStaerkeVon(e) / 2;
}
