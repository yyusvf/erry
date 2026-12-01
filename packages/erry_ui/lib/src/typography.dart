import 'package:flutter/painting.dart';

/// Schriftskala aus docs/STIL.md, Abschnitt 7.
///
/// Inter wird als variable Schrift mitgeliefert. Gewicht und optische Größe
/// werden deshalb zusätzlich als Achsen gesetzt; ab 20 px greift die
/// Display-Form. Bündige Ziffern gibt es über [ziffern], nur dort, wo Zahlen
/// untereinanderstehen (Inter macht damit sonst auch Bindestriche breit).
abstract final class ErryText {
  static const String _family = 'Inter';
  static const String _package = 'erry_ui';

  static TextStyle _style({
    required double size,
    required int weight,
    required double height,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: _family,
      package: _package,
      fontSize: size,
      fontWeight: FontWeight.values.firstWhere((w) => w.value == weight),
      height: height,
      letterSpacing: size * tracking,
      fontVariations: [
        FontVariation.weight(weight.toDouble()),
        FontVariation.opticalSize(size.clamp(14, 32)),
      ],
    );
  }

  /// Gruppen, Metadaten.
  static final TextStyle beschriftung = _style(
    size: 11,
    weight: 500,
    height: 1.3,
    tracking: 0.01,
  );

  static final TextStyle klein = _style(size: 12, weight: 400, height: 1.4);

  /// Leisten, Listen, Panels.
  static final TextStyle oberflaeche = _style(
    size: 13,
    weight: 400,
    height: 1.4,
  );

  /// Oberfläche, aktiv oder hervorgehoben.
  static final TextStyle oberflaecheAktiv = _style(
    size: 13,
    weight: 500,
    height: 1.4,
  );

  /// Fließtext in Text-Seiten.
  static final TextStyle fliesstext = _style(
    size: 15,
    weight: 400,
    height: 1.6,
  );

  /// Überschrift 3 in Text-Seiten: Fließtext in 600.
  static final TextStyle fliesstextFett = _style(
    size: 15,
    weight: 600,
    height: 1.6,
  );

  static final TextStyle zwischenueberschrift = _style(
    size: 17,
    weight: 600,
    height: 1.35,
    tracking: -0.01,
  );

  static final TextStyle seitentitel = _style(
    size: 22,
    weight: 600,
    height: 1.2,
    tracking: -0.02,
  );

  /// Projekttitel in der Übersicht.
  static final TextStyle projekttitel = _style(
    size: 30,
    weight: 600,
    height: 1.1,
    tracking: -0.025,
  );

  /// Bündige (tabellarische) Ziffern für Uhrzeiten, Daten, Zähler, Maße.
  static TextStyle ziffern(TextStyle s) =>
      s.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
