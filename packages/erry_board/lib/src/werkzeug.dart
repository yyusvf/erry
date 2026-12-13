import 'dart:math' as math;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'element_stil.dart';
import 'szene.dart';

/// Werkzeuge der Palette (PHASE-2.md, Schritte 3 und 8).
enum Werkzeug {
  auswahl,
  text,
  notiz,
  rechteck,
  ellipse,
  linie,
  pfeil,
  rahmen,

  /// Freihand (PHASE-4.md, 8): zeichnet Striche, der Radierer löscht sie.
  stift,
  radierer;

  /// Legt eine Linie an (Linie oder Pfeil).
  bool get zeichnetLinie => this == linie || this == pfeil;

  /// Welche Art Element das Werkzeug anlegt (Auswahl: keine).
  ElementArt? get art => switch (this) {
    auswahl => null,
    text => ElementArt.text,
    notiz => ElementArt.notiz,
    rechteck || ellipse || linie || pfeil => ElementArt.form,
    rahmen => ElementArt.rahmen,
    stift => ElementArt.freihand,
    radierer => null,
  };

  /// Inhalt neuer Formen.
  String get formInhalt => switch (this) {
    ellipse => 'ellipse',
    linie || pfeil => 'linie',
    _ => 'rechteck',
  };

  /// Rechteck bei Klick ohne Ziehen: Standardgröße mittig um [p]
  /// (STIL.md, 9).
  Rect standard(Offset p) => switch (this) {
    text => Rect.fromLTWH(
      p.dx,
      p.dy - ErryBoard.textSchrift * 0.8,
      ErryBoard.textBreite,
      ErryBoard.textSchrift * 1.6,
    ),
    notiz => Rect.fromCenter(
      center: p,
      width: ErryBoard.notizGroesse.width,
      height: ErryBoard.notizGroesse.height,
    ),
    ellipse => Rect.fromCenter(
      center: p,
      width: ErryBoard.ellipseGroesse.width,
      height: ErryBoard.ellipseGroesse.height,
    ),
    // Ein Klick legt ein A4-Blatt hoch an.
    rahmen => Rect.fromCenter(
      center: p,
      width: ErryBoard.papierFormate['A4']!.width,
      height: ErryBoard.papierFormate['A4']!.height,
    ),
    linie || pfeil => Rect.fromLTWH(
      p.dx - ErryBoard.linieLaenge / 2,
      p.dy,
      ErryBoard.linieLaenge,
      0,
    ),
    _ => Rect.fromCenter(
      center: p,
      width: ErryBoard.rechteckGroesse.width,
      height: ErryBoard.rechteckGroesse.height,
    ),
  };
}

/// Schrift eines Text- oder Notiz-Elements. Zeichnen und Textfeld nutzen
/// genau diese, damit das Textfeld deckungsgleich über dem Text liegt.
TextStyle elementSchrift(BoardElement e, ErryColors farben) {
  final schrift = ElementStil.schriftVon(e);
  final groesse = ElementStil.schriftGroesseVon(e);
  final opsz = schrift.optischeGroesse;
  return TextStyle(
    fontFamily: schrift.familie,
    package: 'erry_ui',
    fontSize: groesse,
    height: ElementStil.zeilenabstandVon(e),
    letterSpacing: ElementStil.zeichenabstandVon(e),
    color: ElementStil.textFarbeVon(e, farben),
    fontVariations: [
      FontVariation('wght', ElementStil.gewichtVon(e)),
      if (opsz != null) FontVariation('opsz', groesse.clamp(opsz.$1, opsz.$2)),
    ],
  );
}

/// Bereich, in dem der Text eines Elements steht (Board-Koordinaten).
Rect textBereich(BoardElement e) {
  final r = e.rechteck;
  final innen = ElementStil.innenabstandVon(e);
  final x = math.min(innen, r.width / 2);
  final y = math.min(innen, r.height / 2);
  return Rect.fromLTRB(r.left + x, r.top + y, r.right - x, r.bottom - y);
}

/// Höhe, die ein Text-Element für seinen Text braucht (mit Innenabstand),
/// z. B. nachdem Schriftgröße oder Zeilenabstand geändert wurden.
double textHoehe(BoardElement e, {String? text}) {
  final innen = ElementStil.innenabstandVon(e);
  final tp = TextPainter(
    text: TextSpan(
      // Eine leere Zeile ist so hoch wie eine mit Text.
      text: (text ?? e.inhalt).isEmpty ? ' ' : (text ?? e.inhalt),
      style: elementSchrift(e, ErryColors.light),
    ),
    textAlign: ElementStil.textAusrichtung(e),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: math.max(e.breite - 2 * innen, 1));
  final h = tp.height + 2 * innen;
  tp.dispose();
  return h;
}
