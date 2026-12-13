import 'package:flutter/painting.dart';

/// Ein Abstandsmaß beim Einrasten (Board-Koordinaten): Strecke von [a] nach
/// [b], beschriftet mit ihrer Länge (STIL.md, 9).
class AbstandsMass {
  const AbstandsMass(this.a, this.b);

  final Offset a;
  final Offset b;

  double get wert => (b - a).distance;
}

/// Ergebnis des Einrastens: Verschiebung, die angelegt werden soll, dazu
/// Hilfslinien und Abstandsmaße zum Anzeigen (PHASE-4.md, Schritt 1).
class Eingerastet {
  const Eingerastet(this.versatz, this.linien, this.masse);

  static const keins = Eingerastet(Offset.zero, [], []);

  final Offset versatz;
  final List<(Offset, Offset)> linien;
  final List<AbstandsMass> masse;
}

/// Rastet ein Rechteck an Kanten und Mitten anderer Rechtecke ein.
///
/// [xs] und [ys] sind die Werte des bewegten Rechtecks, die einrasten
/// dürfen (beim Verschieben links, Mitte, rechts; beim Größe ändern nur die
/// gezogene Kante). [fang] ist der Fangbereich in Board-Einheiten.
/// Mit [abstaende] rastet es außerdem mittig zwischen zwei Nachbarn ein.
Eingerastet einrastenAn({
  required Rect bewegt,
  required List<double> xs,
  required List<double> ys,
  required List<Rect> andere,
  required double fang,
  bool abstaende = false,
}) {
  double? bestX;
  double? bestY;
  for (final o in andere) {
    for (final ziel in [o.left, o.center.dx, o.right]) {
      for (final x in xs) {
        final d = ziel - x;
        if (d.abs() <= fang && (bestX == null || d.abs() < bestX.abs())) {
          bestX = d;
        }
      }
    }
    for (final ziel in [o.top, o.center.dy, o.bottom]) {
      for (final y in ys) {
        final d = ziel - y;
        if (d.abs() <= fang && (bestY == null || d.abs() < bestY.abs())) {
          bestY = d;
        }
      }
    }
  }

  final masse = <AbstandsMass>[];
  if (abstaende) {
    final h = _mittig(bewegt, andere, fang, waagrecht: true);
    if (h != null && (bestX == null || h.$1.abs() < bestX.abs())) {
      bestX = h.$1;
    }
    final v = _mittig(bewegt, andere, fang, waagrecht: false);
    if (v != null && (bestY == null || v.$1.abs() < bestY.abs())) {
      bestY = v.$1;
    }
  }

  final versatz = Offset(bestX ?? 0, bestY ?? 0);
  final r = bewegt.shift(versatz);
  final linien = <(Offset, Offset)>[];
  // Hilfslinien über alle Rechtecke, die jetzt bündig liegen.
  bool gleich(double a, double b) => (a - b).abs() < 0.01;
  if (bestX != null) {
    for (final x in xs) {
      final xn = x + versatz.dx;
      var oben = r.top;
      var unten = r.bottom;
      var treffer = false;
      for (final o in andere) {
        if ([o.left, o.center.dx, o.right].any((z) => gleich(z, xn))) {
          treffer = true;
          if (o.top < oben) oben = o.top;
          if (o.bottom > unten) unten = o.bottom;
        }
      }
      if (treffer) linien.add((Offset(xn, oben), Offset(xn, unten)));
    }
  }
  if (bestY != null) {
    for (final y in ys) {
      final yn = y + versatz.dy;
      var links = r.left;
      var rechts = r.right;
      var treffer = false;
      for (final o in andere) {
        if ([o.top, o.center.dy, o.bottom].any((z) => gleich(z, yn))) {
          treffer = true;
          if (o.left < links) links = o.left;
          if (o.right > rechts) rechts = o.right;
        }
      }
      if (treffer) linien.add((Offset(links, yn), Offset(rechts, yn)));
    }
  }
  if (abstaende) {
    for (final waagrecht in [true, false]) {
      final n = _nachbarn(r, andere, waagrecht: waagrecht);
      if (n == null) continue;
      final (vor, nach) = n;
      if (waagrecht) {
        final a = r.left - vor.right;
        final b = nach.left - r.right;
        if (a > 0 && gleich(a, b)) {
          final y = r.center.dy;
          masse
            ..add(AbstandsMass(Offset(vor.right, y), Offset(r.left, y)))
            ..add(AbstandsMass(Offset(r.right, y), Offset(nach.left, y)));
        }
      } else {
        final a = r.top - vor.bottom;
        final b = nach.top - r.bottom;
        if (a > 0 && gleich(a, b)) {
          final x = r.center.dx;
          masse
            ..add(AbstandsMass(Offset(x, vor.bottom), Offset(x, r.top)))
            ..add(AbstandsMass(Offset(x, r.bottom), Offset(x, nach.top)));
        }
      }
    }
  }
  if (linien.isEmpty && masse.isEmpty) {
    return Eingerastet(versatz, const [], const []);
  }
  return Eingerastet(versatz, linien, masse);
}

/// Nächster Nachbar davor und dahinter, die sich mit [r] quer überlappen.
(Rect, Rect)? _nachbarn(Rect r, List<Rect> andere, {required bool waagrecht}) {
  Rect? vor;
  Rect? nach;
  for (final o in andere) {
    final quer = waagrecht
        ? o.top < r.bottom && r.top < o.bottom
        : o.left < r.right && r.left < o.right;
    if (!quer) continue;
    if (waagrecht) {
      if (o.right <= r.left + 0.01 && (vor == null || o.right > vor.right)) {
        vor = o;
      }
      if (o.left >= r.right - 0.01 && (nach == null || o.left < nach.left)) {
        nach = o;
      }
    } else {
      if (o.bottom <= r.top + 0.01 && (vor == null || o.bottom > vor.bottom)) {
        vor = o;
      }
      if (o.top >= r.bottom - 0.01 && (nach == null || o.top < nach.top)) {
        nach = o;
      }
    }
  }
  if (vor == null || nach == null) return null;
  return (vor, nach);
}

/// Versatz, der [r] mittig zwischen seine Nachbarn legt (gleiche Abstände).
(double,)? _mittig(
  Rect r,
  List<Rect> andere,
  double fang, {
  required bool waagrecht,
}) {
  final n = _nachbarn(r, andere, waagrecht: waagrecht);
  if (n == null) return null;
  final (vor, nach) = n;
  final d = waagrecht
      ? ((nach.left - r.right) - (r.left - vor.right)) / 2
      : ((nach.top - r.bottom) - (r.top - vor.bottom)) / 2;
  if (d.abs() > fang) return null;
  return (d,);
}
