import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'kamera.dart';
import 'szene.dart';

/// Farbe aus „#RRGGBB“ oder „#AARRGGBB“; sonst [ersatz].
Color farbeAus(Object? wert, Color ersatz) {
  if (wert is! String || !wert.startsWith('#')) return ersatz;
  final h = wert.substring(1);
  final v = int.tryParse(h, radix: 16);
  if (v == null) return ersatz;
  return h.length == 6 ? Color(0xFF000000 | v) : Color(v);
}

/// Gesetzte Texte zwischenspeichern: Textlayout ist teuer, beim Verschieben
/// und Zoomen ändert sich der Text nicht.
class TextSpeicher {
  TextSpeicher({this.groesse = 2000});

  final int groesse;
  final _eintraege = <String, TextPainter>{}; // behält die Reihenfolge

  TextPainter holen(String text, TextStyle stil, double breite) {
    final schluessel = '$breite|${stil.hashCode}|$text';
    final da = _eintraege.remove(schluessel);
    if (da != null) {
      _eintraege[schluessel] = da; // nach hinten = zuletzt benutzt
      return da;
    }
    final tp = TextPainter(
      text: TextSpan(text: text, style: stil),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: math.max(breite, 1));
    _eintraege[schluessel] = tp;
    if (_eintraege.length > groesse) {
      _eintraege.remove(_eintraege.keys.first)?.dispose();
    }
    return tp;
  }
}

/// Zeichnet das ganze Board in eine einzige Schicht (KONZEPT.md, 6).
class BoardMaler extends CustomPainter {
  BoardMaler({
    required this.szene,
    required this.kamera,
    required this.farben,
    required this.texte,
    this.raster = true,
  }) : _stand = szene.stand,
       super(repaint: kamera);

  final Szene szene;
  final Kamera kamera;
  final ErryColors farben;
  final TextSpeicher texte;
  final bool raster;

  /// Für Messungen: wie viele Elemente zuletzt gezeichnet wurden.
  static int zuletztGezeichnet = 0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = farben.flaeche);
    if (raster) _raster(canvas, size);
    final z = kamera.zoom;
    final sichtbar = szene.sichtbar(kamera.sichtbar(size));
    zuletztGezeichnet = sichtbar.length;
    canvas
      ..save()
      ..translate(kamera.pan.dx, kamera.pan.dy)
      ..scale(z);
    for (final e in sichtbar) {
      if (e.drehung != 0) {
        final m = e.mitte;
        canvas
          ..save()
          ..translate(m.dx, m.dy)
          ..rotate(e.drehung)
          ..translate(-m.dx, -m.dy);
      }
      switch (e.art) {
        case ElementArt.notiz:
          _notiz(canvas, e, z);
        case ElementArt.text:
          _text(canvas, e, z);
        case ElementArt.form:
          _form(canvas, e);
        case ElementArt.bild:
        case ElementArt.pdf:
          // Bilder und PDFs kommen in den Schritten 5 und 6.
          canvas.drawRect(e.rechteck, Paint()..color = farben.hover);
      }
      if (e.drehung != 0) canvas.restore();
    }
    canvas.restore();
  }

  /// Punkt-Raster (STIL.md, 9): feste Punktgröße, ausgedünnt beim
  /// Herauszoomen.
  void _raster(Canvas canvas, Size size) {
    var schritt = ErryBoard.raster;
    while (schritt * kamera.zoom < ErryBoard.rasterMinAbstand) {
      schritt *= 2;
    }
    final welt = kamera.sichtbar(size);
    final p = Paint()
      ..color = farben.raster
      ..strokeWidth = ErryBoard.rasterPunkt
      ..strokeCap = StrokeCap.round;
    final punkte = <Offset>[];
    final x0 = (welt.left / schritt).floor() * schritt;
    final y0 = (welt.top / schritt).floor() * schritt;
    for (var x = x0; x <= welt.right; x += schritt) {
      for (var y = y0; y <= welt.bottom; y += schritt) {
        punkte.add(kamera.weltZuBild(Offset(x, y)));
      }
    }
    canvas.drawPoints(PointMode.points, punkte, p);
  }

  void _notiz(Canvas canvas, BoardElement e, double z) {
    final r = RRect.fromRectAndRadius(
      e.rechteck,
      const Radius.circular(ErryBoard.notizRadius),
    );
    // Leichter Schatten ohne Weichzeichner (günstig bei vielen Notizen).
    for (final (versatz, alpha) in [(1.0, 0x08), (3.0, 0x06), (6.0, 0x04)]) {
      canvas.drawRRect(
        r.shift(Offset(0, versatz)),
        Paint()..color = Color.fromARGB(alpha, 0, 0, 0),
      );
    }
    canvas.drawRRect(
      r,
      Paint()
        ..color = farbeAus(e.stil['fuellung'], ErryBoard.notizFarben.first),
    );
    if (e.inhalt.isEmpty) return;
    const innen = ErryBoard.notizInnen;
    final groesse =
        (e.stil['schriftGroesse'] as num?)?.toDouble() ??
        ErryBoard.notizSchrift;
    final innenRect = e.rechteck.deflate(innen);
    if (groesse * z < 3) {
      _textBalken(canvas, innenRect, groesse, ErryBoard.notizText);
      return;
    }
    final tp = texte.holen(
      e.inhalt,
      ErryText.fliesstext.copyWith(
        fontSize: groesse,
        color: farbeAus(e.stil['textFarbe'], ErryBoard.notizText),
      ),
      innenRect.width,
    );
    canvas
      ..save()
      ..clipRect(innenRect);
    tp.paint(canvas, innenRect.topLeft);
    canvas.restore();
  }

  void _text(Canvas canvas, BoardElement e, double z) {
    final groesse =
        (e.stil['schriftGroesse'] as num?)?.toDouble() ?? ErryBoard.textSchrift;
    final farbe = farbeAus(e.stil['textFarbe'], farben.text1);
    if (groesse * z < 3) {
      _textBalken(canvas, e.rechteck, groesse, farbe);
      return;
    }
    final gewicht = (e.stil['gewicht'] as num?)?.toInt() ?? 400;
    final tp = texte.holen(
      e.inhalt,
      ErryText.fliesstext.copyWith(
        fontSize: groesse,
        color: farbe,
        fontVariations: [FontVariation('wght', gewicht.toDouble())],
      ),
      e.breite,
    );
    tp.paint(canvas, e.rechteck.topLeft);
  }

  /// Sehr klein gezoomter Text: graue Balken statt Buchstaben (spart
  /// Rechenzeit und sieht ruhiger aus).
  void _textBalken(Canvas canvas, Rect r, double groesse, Color farbe) {
    final p = Paint()..color = farbe.withValues(alpha: 0.18);
    final zeile = groesse * 1.4;
    for (
      var y = r.top;
      y + groesse <= r.bottom && y < r.top + zeile * 6;
      y += zeile
    ) {
      canvas.drawRect(
        Rect.fromLTWH(r.left, y + groesse * 0.2, r.width * 0.85, groesse * 0.6),
        p,
      );
    }
  }

  void _form(Canvas canvas, BoardElement e) {
    final rahmen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          (e.stil['rahmenStaerke'] as num?)?.toDouble() ?? ErryBoard.formRahmen
      ..color = farbeAus(e.stil['rahmenFarbe'], farben.text2);
    final fuellung = e.stil['fuellung'] == null
        ? null
        : (Paint()..color = farbeAus(e.stil['fuellung'], farben.karte));
    final r = e.rechteck;
    switch (e.inhalt) {
      case 'ellipse':
        if (fuellung != null) canvas.drawOval(r, fuellung);
        canvas.drawOval(r, rahmen);
      case 'linie':
        canvas.drawLine(r.topLeft, r.bottomRight, rahmen);
      default:
        final radius = (e.stil['ecken'] as num?)?.toDouble() ?? 0;
        final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
        if (fuellung != null) canvas.drawRRect(rr, fuellung);
        canvas.drawRRect(rr, rahmen);
    }
  }

  @override
  bool shouldRepaint(BoardMaler alt) =>
      alt.szene != szene ||
      alt.farben != farben ||
      alt.raster != raster ||
      alt._stand != _stand;

  /// Stand der Szene beim Erzeugen; ändert er sich, wird neu gezeichnet.
  final int _stand;
}
