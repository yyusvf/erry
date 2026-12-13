import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'auswahl.dart';
import 'bearbeiten.dart';
import 'element_stil.dart';
import 'kamera.dart';
import 'szene.dart';

/// Welche Griffe die Auswahl hat und wo sie auf dem Bildschirm liegen.
/// Einzeln: Griffe am (gedrehten) Element, Linie: zwei Endpunkte;
/// mehrere: Griffe am gemeinsamen Umriss, ohne Drehen.
List<(Griff, Offset)> griffeAufBild(List<BoardElement> elemente, Kamera k) {
  // Gesperrtes hat keine Griffe (STIL.md, 9).
  if (elemente.isEmpty || elemente.any(ElementStil.gesperrtVon)) {
    return const [];
  }
  if (elemente.length == 1) {
    final e = elemente.single;
    if (e.istLinie) {
      return [
        (Griff.linienStart, k.weltZuBild(griffPunkt(e, Griff.linienStart))),
        (Griff.linienEnde, k.weltZuBild(griffPunkt(e, Griff.linienEnde))),
      ];
    }
    final oben = k.weltZuBild(griffPunkt(e, Griff.oben));
    final richtung = Offset(math.sin(e.drehung), -math.cos(e.drehung));
    return [
      for (final g in Griff.values.take(8)) (g, k.weltZuBild(griffPunkt(e, g))),
      // Rahmen sind Papier und drehen sich nicht.
      if (!e.istRahmen)
        (Griff.drehen, oben + richtung * ErryBoard.drehgriffAbstand),
    ];
  }
  final u = umrissVon(elemente)!;
  return [
    for (final g in Griff.values.take(8))
      (
        g,
        k.weltZuBild(
          Offset(
            u.center.dx + g.fx * u.width / 2,
            u.center.dy + g.fy * u.height / 2,
          ),
        ),
      ),
  ];
}

/// Leichte Schicht über dem Inhalt: Auswahlrahmen, Griffe, Lasso
/// (STIL.md, 9; KONZEPT.md, 6 „zwei Schichten“).
class AuswahlMaler extends CustomPainter {
  AuswahlMaler({
    required this.szene,
    required this.auswahl,
    required this.kamera,
    required this.farben,
    this.griffe = true,
  }) : _stand = szene.stand,
       super(repaint: Listenable.merge([szene, auswahl, kamera]));

  final Szene szene;
  final Auswahl auswahl;
  final Kamera kamera;
  final ErryColors farben;

  /// Aus, solange ein Textfeld offen ist.
  final bool griffe;

  @override
  void paint(Canvas canvas, Size size) {
    final elemente = [for (final id in auswahl.ids) ?szene.element(id)];
    final mehrere = elemente.length > 1;
    for (final e in elemente) {
      _rahmen(canvas, e, saum: !mehrere);
    }
    if (mehrere) {
      final u = umrissVon(elemente)!;
      _polygon(canvas, [
        kamera.weltZuBild(u.topLeft),
        kamera.weltZuBild(u.topRight),
        kamera.weltZuBild(u.bottomRight),
        kamera.weltZuBild(u.bottomLeft),
      ], saum: true);
    }
    if (griffe) {
      for (final (g, p) in griffeAufBild(elemente, kamera)) {
        _griff(canvas, p, rund: g == Griff.drehen);
      }
    }
    final l = auswahl.lasso;
    if (l != null) _lasso(canvas, l);
    final ziel = auswahl.andockZiel;
    if (ziel != null) {
      canvas.drawRect(
        Rect.fromPoints(
          kamera.weltZuBild(ziel.topLeft),
          kamera.weltZuBild(ziel.bottomRight),
        ),
        _linie(1),
      );
    }
    _hilfslinien(canvas);
  }

  /// Hilfslinien und Abstandsmaße beim Einrasten (STIL.md, 9).
  void _hilfslinien(Canvas canvas) {
    final ein = auswahl.eingerastet;
    for (final (a, b) in ein.linien) {
      final p = kamera.weltZuBild(a);
      final q = kamera.weltZuBild(b);
      canvas
        ..drawLine(p, q, _saum(1))
        ..drawLine(p, q, _linie(1));
    }
    for (final m in ein.masse) {
      final p = kamera.weltZuBild(m.a);
      final q = kamera.weltZuBild(m.b);
      canvas
        ..drawLine(p, q, _saum(1))
        ..drawLine(p, q, _linie(1));
      // Enden als kurze Querstriche.
      final d = q - p;
      final n = d.distance == 0
          ? Offset.zero
          : Offset(-d.dy, d.dx) / d.distance * (ErryBoard.griff / 2);
      for (final e in [p, q]) {
        canvas.drawLine(e - n, e + n, _linie(1));
      }
      _chip(canvas, (p + q) / 2, m.wert.round().toString());
    }
  }

  void _chip(Canvas canvas, Offset mitte, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: ErryText.beschriftung.copyWith(color: farben.text1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const innen = ErryBoard.massChipInnen;
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: mitte,
        width: tp.width + 2 * innen,
        height: tp.height + innen,
      ),
      const Radius.circular(ErryRadius.s),
    );
    canvas.drawRRect(r, Paint()..color = farben.glasDeckend);
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = farben.linie,
    );
    tp.paint(canvas, mitte - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  void _rahmen(Canvas canvas, BoardElement e, {required bool saum}) {
    if (e.istLinie) {
      final a = kamera.weltZuBild(griffPunkt(e, Griff.linienStart));
      final b = kamera.weltZuBild(griffPunkt(e, Griff.linienEnde));
      if (saum) canvas.drawLine(a, b, _saum());
      canvas.drawLine(a, b, _linie(saum ? ErryBoard.auswahlRahmen : 1));
      return;
    }
    _polygon(canvas, [
      for (final g in [
        Griff.obenLinks,
        Griff.obenRechts,
        Griff.untenRechts,
        Griff.untenLinks,
      ])
        kamera.weltZuBild(griffPunkt(e, g)),
    ], saum: saum);
  }

  void _polygon(Canvas canvas, List<Offset> punkte, {required bool saum}) {
    final pfad = Path()..addPolygon(punkte, true);
    if (saum) canvas.drawPath(pfad, _saum());
    canvas.drawPath(pfad, _linie(saum ? ErryBoard.auswahlRahmen : 1));
  }

  Paint _linie(double staerke) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = staerke
    ..color = farben.auswahl;

  Paint _saum([double staerke = ErryBoard.auswahlRahmen]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = staerke + 2 * ErryBoard.auswahlSaum
    ..color = farben.halo;

  void _griff(Canvas canvas, Offset p, {required bool rund}) {
    final fuellung = Paint()..color = farben.flaeche;
    final rand = _linie(ErryBoard.auswahlRahmen);
    if (rund) {
      canvas
        ..drawCircle(p, ErryBoard.drehgriff / 2, fuellung)
        ..drawCircle(p, ErryBoard.drehgriff / 2, rand);
      return;
    }
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: p,
        width: ErryBoard.griff,
        height: ErryBoard.griff,
      ),
      const Radius.circular(ErryBoard.griffRadius),
    );
    canvas
      ..drawRRect(r, fuellung)
      ..drawRRect(r, rand);
  }

  void _lasso(Canvas canvas, Rect welt) {
    final r = Rect.fromPoints(
      kamera.weltZuBild(welt.topLeft),
      kamera.weltZuBild(welt.bottomRight),
    );
    canvas.drawRect(
      r,
      Paint()
        ..color = farben.auswahl.withValues(alpha: ErryBoard.lassoFuellung),
    );
    final p = _linie(1);
    const strich = 4.0;
    void gestrichelt(Offset a, Offset b) {
      final d = b - a;
      final l = d.distance;
      if (l == 0) return;
      for (var t = 0.0; t < l; t += strich * 2) {
        canvas.drawLine(
          a + d * (t / l),
          a + d * (math.min(t + strich, l) / l),
          p,
        );
      }
    }

    gestrichelt(r.topLeft, r.topRight);
    gestrichelt(r.topRight, r.bottomRight);
    gestrichelt(r.bottomRight, r.bottomLeft);
    gestrichelt(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(AuswahlMaler alt) =>
      alt.szene != szene ||
      alt.farben != farben ||
      alt.griffe != griffe ||
      alt._stand != _stand;

  final int _stand;
}
