import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:erry_core/erry_core.dart';
import 'package:flutter/painting.dart';

import 'bearbeiten.dart';
import 'grafik_speicher.dart';
import 'szene.dart';

/// Rendert einen Ausschnitt einer PDF-Seite: Die ganze Seite wäre
/// [ganzBreite] × [ganzHoehe] Pixel groß; gebraucht wird das Stück ab
/// ([x], [y]) mit [breite] × [hoehe] Pixeln. Null, wenn die Datei fehlt
/// oder kein PDF ist.
typedef PdfRendern = Future<ui.Image?> Function(
  String datei,
  int seite, {
  required int x,
  required int y,
  required int breite,
  required int hoehe,
  required int ganzBreite,
  required int ganzHoehe,
});

/// PDF-Seiten auf dem Board (PHASE-2.md, Schritt 6). Bis 2048 Pixel Breite
/// auf dem Bildschirm wird die ganze Seite in einer Stufe gerendert;
/// darüber nur die sichtbaren Kacheln (1024 × 1024) in der nötigen
/// Auflösung – so bleiben Pläne auch bei 800 % scharf, ohne dass eine
/// riesige Seite im Speicher liegt. Bis eine Kachel da ist, liegt die
/// ganze Seite in geringerer Auflösung darunter.
class PdfSpeicher extends GrafikSpeicher {
  PdfSpeicher({
    required this.rendern,
    super.budget = 192 * 1024 * 1024,
    super.gleichzeitig,
  });

  final PdfRendern rendern;

  /// Seitenbreite in Bildschirmpixeln je Stufe für die ganze Seite.
  static const stufen = [256, 1024, 2048];

  /// Kantenlänge einer Kachel in Pixeln.
  static const kachel = 1024;

  /// Höchste Auflösung (Seitenbreite in Pixeln).
  static const hoechstens = 16384;

  /// Seite eines PDF-Elements (0 = erste).
  static int seiteVon(BoardElement e) =>
      (e.stil['seite'] as num?)?.toInt() ?? 0;

  /// Zeichnet die Seite von [e] in dessen Rechteck (Board-Koordinaten; die
  /// Leinwand ist schon verschoben, gezoomt und gedreht). [sichtbar]: der
  /// sichtbare Teil des Boards. Gibt zurück, ob schon etwas zu sehen war.
  bool zeichnen(
    Canvas c,
    BoardElement e, {
    required double zoom,
    required double pixelDichte,
    required Rect sichtbar,
  }) {
    final datei = e.datei;
    if (datei == null || kaputt(datei) || e.breite <= 0 || e.hoehe <= 0) {
      return false;
    }
    final seite = seiteVon(e);
    final r = e.rechteck;
    final verhaeltnis = e.hoehe / e.breite;
    final pixel = e.breite * zoom * pixelDichte;
    final stift = Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = false;

    // Grundlage: die ganze Seite in der passenden Stufe (oder was da ist).
    final grund = _ganzeSeite(datei, seite, math.min(pixel, 2048), verhaeltnis);
    if (grund != null) _bildIn(c, grund, r, stift);
    if (pixel <= stufen.last) return grund != null;

    // Darüber scharfe Kacheln für den sichtbaren Teil.
    var s = stufen.last * 2;
    while (s < pixel && s < hoechstens) {
      s *= 2;
    }
    final h = (s * verhaeltnis).round();
    final teil = _sichtbarImElement(e, sichtbar).intersect(r);
    if (teil.width <= 0 || teil.height <= 0) return grund != null;
    int spalte(double x) => ((x - r.left) / r.width * s / kachel).floor();
    int zeile(double y) => ((y - r.top) / r.height * h / kachel).floor();
    final maxSpalte = (s - 1) ~/ kachel;
    final maxZeile = (h - 1) ~/ kachel;
    var etwas = grund != null;
    for (
      var ky = zeile(teil.top);
      ky <= math.min(zeile(teil.bottom), maxZeile);
      ky++
    ) {
      for (
        var kx = spalte(teil.left);
        kx <= math.min(spalte(teil.right), maxSpalte);
        kx++
      ) {
        if (kx < 0 || ky < 0) continue;
        final schluessel = '$datei|$seite|k$s|$kx|$ky|$h';
        final b = vorhanden(schluessel);
        if (b == null) {
          anstellen(schluessel);
          continue;
        }
        final x0 = kx * kachel;
        final y0 = ky * kachel;
        final ziel = Rect.fromLTWH(
          r.left + x0 / s * r.width,
          r.top + y0 / h * r.height,
          b.width / s * r.width,
          b.height / h * r.height,
        );
        _bildIn(c, b, ziel, stift);
        etwas = true;
      }
    }
    return etwas;
  }

  ui.Image? _ganzeSeite(String datei, int seite, double pixel, double v) {
    var stufe = stufen.last;
    for (final s in stufen) {
      if (s >= pixel) {
        stufe = s;
        break;
      }
    }
    final passend = vorhanden('$datei|$seite|g$stufe|$v');
    if (passend != null) return passend;
    anstellen('$datei|$seite|g$stufe|$v');
    ui.Image? kleiner;
    for (final s in stufen) {
      final b = vorhanden('$datei|$seite|g$s|$v');
      if (b == null) continue;
      if (s > stufe) return b;
      kleiner = b;
    }
    return kleiner;
  }

  static void _bildIn(Canvas c, ui.Image b, Rect ziel, Paint stift) =>
      c.drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        ziel,
        stift,
      );

  /// Sichtbarer Teil des Boards im (ungedrehten) System des Elements.
  static Rect _sichtbarImElement(BoardElement e, Rect sichtbar) {
    if (e.drehung == 0) return sichtbar;
    final ecken = [
      sichtbar.topLeft,
      sichtbar.topRight,
      sichtbar.bottomLeft,
      sichtbar.bottomRight,
    ].map((p) => inElement(e, p));
    var links = double.infinity;
    var oben = double.infinity;
    var rechts = -double.infinity;
    var unten = -double.infinity;
    for (final p in ecken) {
      links = math.min(links, p.dx);
      oben = math.min(oben, p.dy);
      rechts = math.max(rechts, p.dx);
      unten = math.max(unten, p.dy);
    }
    return Rect.fromLTRB(links, oben, rechts, unten);
  }

  @override
  Future<ui.Image?> erzeugen(String schluessel) {
    // Aufbau: datei|seite|g<stufe>|<verhältnis> oder
    //         datei|seite|k<stufe>|spalte|zeile|<höhe>
    final t = schluessel.split('|');
    final datei = t[0];
    final seite = int.parse(t[1]);
    final s = int.parse(t[2].substring(1));
    if (t[2].startsWith('g')) {
      final h = math.max(1, (s * double.parse(t[3])).round());
      return rendern(
        datei,
        seite,
        x: 0,
        y: 0,
        breite: s,
        hoehe: h,
        ganzBreite: s,
        ganzHoehe: h,
      );
    }
    final kx = int.parse(t[3]);
    final ky = int.parse(t[4]);
    final h = int.parse(t[5]);
    return rendern(
      datei,
      seite,
      x: kx * kachel,
      y: ky * kachel,
      breite: math.min(kachel, s - kx * kachel),
      hoehe: math.min(kachel, h - ky * kachel),
      ganzBreite: s,
      ganzHoehe: h,
    );
  }
}
