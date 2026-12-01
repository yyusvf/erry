import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Radien aus docs/STIL.md, Abschnitt 6.
abstract final class ErryRadius {
  /// Chips, kleine Knöpfe, Tabs, Listeneinträge.
  static const double s = 8;

  /// Eingabefelder, Werkzeugknöpfe, Menüeinträge.
  static const double m = 10;

  /// Panels, Werkzeugpalette, Menüs.
  static const double l = 14;

  /// Dialoge, Sheets auf dem iPhone (nur oben).
  static const double xl = 20;
}

/// Abstände im 4er-Raster, docs/STIL.md, Abschnitt 6.
abstract final class ErrySpace {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x6 = 24;
  static const double x8 = 32;
}

/// Feste Maße, docs/STIL.md, Abschnitt 6.
abstract final class ErrySize {
  static const double seitenleiste = 240;
  static const double seitenleisteMin = 200;
  static const double seitenleisteMax = 320;
  static const double topbar = 46;
  static const double einstellungsPanel = 280;
  static const double listenzeile = 30;

  /// Listenzeile auf Touch-Geräten (iPhone), STIL.md, 12.
  static const double listenzeileTouch = 44;

  /// Zeilenhöhe passend zum Gerät.
  static double zeile(BuildContext context) =>
      ErryAccess.touch(context) ? listenzeileTouch : listenzeile;
  static const double knopf = 28;
  static const Size werkzeugknopf = Size(32, 30);
  static const double aufgabenPanel = 240;
  static const double dialog = 360;

  /// Schnellsuche (⌘K): Breite und Lage (Anteil der Fensterhöhe).
  static const double schnellsuche = 560;
  static const double schnellsucheOben = 0.18;
  static const int schnellsucheTreffer = 8;
  static const double projektPunkt = 7;

  /// Höchste Lesebreite einer Text-Seite.
  static const double lesebreite = 680;

  /// Einzug pro Ebene bei Listen und Checkboxen in Text-Seiten.
  static const double texteinzug = 24;

  /// Checkbox-Kreis bei Aufgaben und in Text-Seiten.
  static const double haken = 15;

  /// Glas darf (außer Dialogen und Schnellsuche) nicht größer werden.
  static const Size glasMax = Size(360, 480);
}

/// Schatten aus docs/STIL.md, Abschnitt 4.
abstract final class ErryShadow {
  static const List<BoxShadow> schwebend = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 14), blurRadius: 34),
  ];

  static const List<BoxShadow> overlay = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x2E000000), offset: Offset(0, 28), blurRadius: 70),
  ];

  static const List<BoxShadow> aktivKarte = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
  ];
}

/// Glas-Rezepte aus docs/STIL.md, Abschnitt 4.
abstract final class ErryGlassRecipe {
  static const double blurSigma = 20;
  static const double blurSigmaStark = 30;
  static const double blurSigmaSchleier = 8;
  static const double saettigung = 1.7;
}

/// Bewegung aus docs/STIL.md, Abschnitt 11.
abstract final class ErryMotion {
  static const Duration hover = Duration(milliseconds: 120);
  static const Duration druecken = Duration(milliseconds: 90);
  static const Duration panelAuf = Duration(milliseconds: 200);
  static const Duration panelZu = Duration(milliseconds: 150);
  static const Duration dialogAuf = Duration(milliseconds: 240);
  static const Duration seitenleiste = Duration(milliseconds: 300);
  static const Duration tabWechsel = Duration(milliseconds: 180);
  static const Duration zoomTastatur = Duration(milliseconds: 200);
  static const Duration reduziert = Duration(milliseconds: 120);

  static const Curve ausklingend = Curves.easeOutCubic;
  static const Curve dialog = Cubic(0.2, 0.9, 0.3, 1.1);
  static const Curve seitenleisteKurve = Cubic(0.2, 0.9, 0.3, 1);

  /// Gedrückter Knopf wird so klein.
  static const double druckSkalierung = 0.98;

  /// Panels gleiten beim Öffnen so weit hoch.
  static const double panelHub = 6;
}
