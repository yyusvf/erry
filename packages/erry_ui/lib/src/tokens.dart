import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Radien aus docs/STIL.md, Abschnitt 6.
abstract final class ErryRadius {
  /// Kleine Vorschaubilder in Listen (Drive-Browser).
  static const double xs = 4;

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
  /// Vergrößerung der ganzen Oberfläche samt Board am Mac und unter Windows
  /// (STIL.md, „Skalierung“). Auch in MainFlutterWindow.swift eingetragen.
  static const double skalierung = 1;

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

  /// Werkzeugpalette: Trenner zwischen Gruppen und Zoom-Anzeige.
  static const double paletteTrenner = 20;
  static const double paletteTrennerLuft = 4;
  static const double zoomAnzeige = 56;

  /// Hinweis (Tooltip) über dem Knopf.
  static const double hinweisAbstand = 8;
  static const double aufgabenPanel = 240;

  /// Eingangs-Spalte neben einer offenen Seite (PHASE-3.md, Schritt 3).
  static const double eingangSpalte = 240;

  /// Karten in Übersicht und Eingang: Breite und Höhe der Vorschau.
  static const double karte = 220;
  static const double karteVorschau = 140;

  /// Deckkraft einer Karte, während sie gezogen wird.
  static const double ziehenDeckkraft = 0.8;
  static const double dialog = 360;

  /// Drive-Browser (PHASE-3.md, Schritt 5): Breite, Höhe der Liste,
  /// Zeilenhöhe und Vorschau in der Zeile.
  static const double driveBrowser = 560;
  static const double driveListe = 360;
  static const double driveZeile = 36;
  static const double driveVorschau = 24;

  /// Schnellsuche (⌘K): Breite und Lage (Anteil der Fensterhöhe).
  static const double schnellsuche = 560;
  static const double schnellsucheOben = 0.18;
  static const int schnellsucheTreffer = 8;
  static const double projektPunkt = 7;

  /// Höchste Lesebreite einer Text-Seite.
  static const double lesebreite = 680;

  /// Link- und Datei-Karten in Text-Seiten (PHASE-3.md, Schritt 4): volle
  /// Lesebreite, so hoch, Vorschau quadratisch links.
  static const double textKarte = 64;

  /// Vorschau in Erry (Doppelklick): höchstens dieser Anteil des Fensters.
  static const double vorschauAnteil = 0.85;

  /// Vorschau eines Links: so breit wie der Drive-Browser.
  static const double vorschauLink = 560;

  /// Bilder in Text-Seiten lassen sich mit den Griffen bis auf diesen
  /// Anteil der Lesebreite verkleinern.
  static const double textBildMin = 0.15;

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

  /// Umsortieren per Ziehen: andere Einträge gleiten zur Seite, die Kopie
  /// gleitet beim Loslassen an ihren Platz, angehoben um 2 %.
  static const Duration umsortieren = Duration(milliseconds: 200);
  static const Duration ablegen = Duration(milliseconds: 150);
  static const double anheben = 1.02;

  /// Kürzer gedrückt gilt die Leertaste als Tippen (Quick Look), länger
  /// als Halten (Board verschieben).
  static const Duration leertasteTippen = Duration(milliseconds: 400);

  /// So lange muss der Zeiger ruhen, bis ein Hinweis erscheint.
  static const Duration hinweisVerzoegerung = Duration(milliseconds: 500);

  static const Curve ausklingend = Curves.easeOutCubic;
  static const Curve dialog = Cubic(0.2, 0.9, 0.3, 1.1);
  static const Curve seitenleisteKurve = Cubic(0.2, 0.9, 0.3, 1);

  /// Gedrückter Knopf wird so klein.
  static const double druckSkalierung = 0.98;

  /// Panels gleiten beim Öffnen so weit hoch.
  static const double panelHub = 6;

  /// Reibung beim Nachlauf des Boards nach dem Wischen: Anteil der
  /// Geschwindigkeit, der nach einer Sekunde bleibt. 0,99 pro ms wie
  /// Apples „schnelles“ Abbremsen bei Zeichenflächen und Karten
  /// (0,99^1000 ≈ 0,000043); bremst deutlich stärker als Listen.
  static const double schwungReibung = 0.000043;

  /// Langsamer als das (Punkte pro Sekunde) gibt es keinen Nachlauf.
  static const double schwungMindestens = 40;
}

/// Board-Werte aus docs/STIL.md, Abschnitt 9.
abstract final class ErryBoard {
  /// Abstand der Raster-Punkte in Board-Einheiten.
  static const double raster = 22;

  /// Durchmesser der Raster-Punkte auf dem Bildschirm.
  static const double rasterPunkt = 2;

  /// Engster Punktabstand auf dem Bildschirm, sonst ausdünnen.
  static const double rasterMinAbstand = 11;

  static const double zoomMin = 0.05;
  static const double zoomMax = 8;
  static const List<double> zoomStufen = [
    0.1, 0.25, 0.5, 0.75, 1, 1.5, 2, 4, 8, //
  ];

  /// Fangbereich beim Einrasten auf dem Bildschirm (STIL.md, 9).
  static const double einrastFang = 6;

  /// Abstands-Chip beim Einrasten: Innenabstand und Abstand zur Linie.
  static const double massChipInnen = 4;

  /// Rahmen in Papierformaten (STIL.md, 9): Fläche, Name darüber
  /// (Abstand auf dem Bildschirm), Formate in Druckpunkten (hoch).
  static const Color rahmenFlaeche = Color(0xFFFFFFFF);
  static const double rahmenNameAbstand = 6;

  /// Linienenden (STIL.md, 9): Pfeil als Vielfaches der Linienstärke,
  /// Breite im Verhältnis zur Länge, Punkt-Radius.
  static const double pfeilFaktor = 4;
  static const double pfeilMin = 16;
  static const double pfeilBreite = 0.8;
  static const double endPunktFaktor = 1.8;
  static const double endPunktMin = 3;

  /// Verbinder: Nähe zu einer Kantenmitte (Anteil der kürzeren Seite),
  /// ab der das Ende dort statt an der Mitte hängt.
  static const double verbinderKante = 0.25;
  static const Map<String, Size> papierFormate = {
    'A4': Size(595, 842),
    'A3': Size(842, 1191),
    'A2': Size(1191, 1684),
    'A1': Size(1684, 2384),
    'A0': Size(2384, 3370),
  };

  /// Rand bei „Alles zeigen“.
  static const double einpassenRand = 48;

  /// Rand des Board-Vorschaubilds auf der Seiten-Karte.
  static const double vorschauRand = 12;

  /// Notiz-Farben; die erste ist der Standard.
  static const List<Color> notizFarben = [
    Color(0xFFF3E3B5), // Gelb
    Color(0xFFF2D3D6), // Rosa
    Color(0xFFD5E6CF), // Grün
    Color(0xFFD3E1EF), // Blau
    Color(0xFFE1D7EC), // Lila
    Color(0xFFE7E7EA), // Grau
  ];

  /// Text auf Notizen (bleibt dunkel, weil Notizen hell bleiben).
  static const Color notizText = Color(0xFF1C1C1F);
  static const double notizRadius = 4;
  static const double notizInnen = 16;
  static const double notizSchrift = 15;

  static const double textSchrift = 17;
  static const double formRahmen = 1.5;

  /// Freihand (STIL.md, 9): Stärke, Vereinfachung und Radierer-Fang
  /// (beides in Bildschirm-Pixeln), Deckkraft getroffener Striche.
  static const double stiftStaerke = 3;
  static const double stiftGlaettung = 0.75;
  static const double radiererFang = 6;
  static const double radiererBlass = 0.3;

  /// Standardgrößen beim Anlegen per Klick (STIL.md, 9).
  static const double textBreite = 240;
  static const Size notizGroesse = Size(200, 200);
  static const Size rechteckGroesse = Size(160, 120);
  static const Size ellipseGroesse = Size(140, 140);
  static const double linieLaenge = 160;

  /// Bilder beim Hinzufügen: längere Seite höchstens so lang (kleinere
  /// Bilder in ihrer Pixelgröße); mehrere nebeneinander mit [bildAbstand].
  static const double bildGroesse = 480;
  static const double bildAbstand = ErrySpace.x4;

  /// PDF-Seiten: Papier immer weiß (Inhalt, nicht Oberfläche), Rand eine
  /// Haarlinie in `linie`. Längere Seite beim Hinzufügen höchstens
  /// [pdfGroesse] (A4 hoch in Punkten), kleinere Seiten in ihrer Größe.
  static const Color pdfPapier = Color(0xFFFFFFFF);
  static const double pdfGroesse = 842;

  /// Datei-Karten (STIL.md, 9): Größe, Ecken, Leiste unten, Rand der
  /// Vorschau, Formatkürzel ohne Vorschau.
  static const Size dateiGroesse = Size(240, 200);
  static const double dateiEcken = 10;
  static const double dateiLeiste = 56;
  static const double dateiRand = 12;
  static const double dateiFormat = 28;

  /// Link-Karten (STIL.md, 9): Größe, Leiste unten (Titel zweizeilig und
  /// Adresse), Adresse groß ohne Vorschaubild. Ecken, Rand wie Datei-Karten.
  static const Size linkGroesse = Size(280, 240);
  static const double linkLeiste = 72;
  static const double linkAdresse = 20;

  /// Auswahl (STIL.md, 9): Rahmen, Saum, Griffe, Drehgriff.
  static const double auswahlRahmen = 1.25;
  static const double auswahlSaum = 1;
  static const double griff = 8;
  static const double griffRadius = 2;
  static const double drehgriffAbstand = 20;
  static const double drehgriff = 10;

  /// Lasso: Rahmen 1 gestrichelt, Füllung `auswahl` mit 4 %.
  static const double lassoFuellung = 0.04;

  /// Kleiner gezogen zählt als Klick.
  static const double aufziehenMin = 8;

  /// Board-Farben für Füllung, Rahmen und Text (STIL.md, 9); im Panel
  /// zusammen mit den Notizfarben.
  static const List<Color> farbenNeutral = [
    Color(0xFFFFFFFF), // Weiß
    Color(0xFFD1D1D6), // Hellgrau
    Color(0xFF8D8D95), // Grau
    Color(0xFF5C5C64), // Dunkelgrau
    Color(0xFF1C1C1F), // Fast-Schwarz
  ];
  static const List<Color> farbenAkzent = [
    Color(0xFFB5654A), // Terrakotta
    Color(0xFFC49A3C), // Ocker
    Color(0xFF7D8A55), // Oliv
    Color(0xFF4F6D8F), // Taubenblau
    Color(0xFF7A5C7E), // Pflaume
    Color(0xFFC98C8C), // Rosé
  ];

  /// Rahmen-Stile: Strich und Lücke als Vielfaches der Stärke, Lücke
  /// mindestens [musterMin].
  static const double strichLaenge = 4;
  static const double strichLuecke = 3;
  static const double punktLuecke = 2;
  static const double musterMin = 3;

  /// Schatten ohne Weichzeichner: (Versatz nach unten, Deckkraft).
  static const List<(double, double)> schatten = [
    (1, 0.03),
    (3, 0.024),
    (6, 0.016),
  ];

  /// Zeilenabstand von Board-Texten (wie Fließtext).
  static const double zeilenabstand = 1.6;
}

/// Eine Schrift für Board-Texte (STIL.md, 9).
class ErrySchrift {
  const ErrySchrift(
    this.id,
    this.familie,
    this.name,
    this.art, {
    this.gewichtMin = 100,
    this.gewichtMax = 900,
    this.optischeGroesse,
  });

  /// Gespeichert im Stil `schrift` (Teil des Sync-Formats: nie ändern).
  final String id;
  final String familie;
  final String name;
  final String art;
  final double gewichtMin;
  final double gewichtMax;

  /// Bereich der Achse „optische Größe“, falls die Schrift eine hat.
  final (double, double)? optischeGroesse;
}

/// Mitgelieferte Board-Schriften: je eine Art, alle variabel (Gewicht
/// stufenlos) und unter der freien OFL. Die erste ist der Standard.
abstract final class ErrySchriften {
  static const alle = [
    ErrySchrift(
      'inter',
      'Inter',
      'Inter',
      'Grotesk',
      optischeGroesse: (14, 32),
    ),
    ErrySchrift(
      'newsreader',
      'Newsreader',
      'Newsreader',
      'Serif',
      gewichtMin: 200,
      gewichtMax: 800,
      optischeGroesse: (6, 72),
    ),
    ErrySchrift('jost', 'Jost', 'Jost', 'Geometrisch'),
    ErrySchrift(
      'syne',
      'Syne',
      'Syne',
      'Display',
      gewichtMin: 400,
      gewichtMax: 800,
    ),
    ErrySchrift(
      'mono',
      'JetBrainsMono',
      'JetBrains Mono',
      'Mono',
      gewichtMax: 800,
    ),
    ErrySchrift(
      'hand',
      'Caveat',
      'Caveat',
      'Handschrift',
      gewichtMin: 400,
      gewichtMax: 700,
    ),
  ];

  static ErrySchrift von(Object? id) =>
      alle.where((s) => s.id == id).firstOrNull ?? alle.first;
}

/// Inhalt des Einstellungs-Panels (STIL.md, 9).
abstract final class ErryPanel {
  static const double kopf = 32;
  static const double chevron = 14;
  static const double zeile = 28;
  static const double zeilenAbstand = ErrySpace.x2;
  static const double bezeichnung = 84;
  static const double farbfeld = 22;
  static const double farbfeldAbstand = ErrySpace.x2;
  static const int farbenProReihe = 6;
  static const double farbRing = 2;
  static const double farbLuft = 2;
}
