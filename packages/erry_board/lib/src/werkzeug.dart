import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'maler.dart' show farbeAus;
import 'szene.dart';

/// Werkzeuge der Palette (PHASE-2.md, Schritte 3 und 8).
enum Werkzeug {
  auswahl,
  text,
  notiz,
  rechteck,
  ellipse,
  linie;

  /// Welche Art Element das Werkzeug anlegt (Auswahl: keine).
  ElementArt? get art => switch (this) {
    auswahl => null,
    text => ElementArt.text,
    notiz => ElementArt.notiz,
    rechteck || ellipse || linie => ElementArt.form,
  };

  /// Inhalt neuer Formen.
  String get formInhalt => switch (this) {
    ellipse => 'ellipse',
    linie => 'linie',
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
    linie => Rect.fromLTWH(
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
  final notiz = e.art == ElementArt.notiz;
  final groesse =
      (e.stil['schriftGroesse'] as num?)?.toDouble() ??
      (notiz ? ErryBoard.notizSchrift : ErryBoard.textSchrift);
  final gewicht = (e.stil['gewicht'] as num?)?.toDouble() ?? 400;
  return ErryText.fliesstext.copyWith(
    fontSize: groesse,
    color: farbeAus(
      e.stil['textFarbe'],
      notiz ? ErryBoard.notizText : farben.text1,
    ),
    fontVariations: [FontVariation('wght', gewicht)],
  );
}

/// Bereich, in dem der Text eines Elements steht (Board-Koordinaten).
Rect textBereich(BoardElement e) => e.art == ElementArt.notiz
    ? e.rechteck.deflate(ErryBoard.notizInnen)
    : e.rechteck;
