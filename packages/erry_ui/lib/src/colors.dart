import 'dart:ui';

/// Farbtokens aus docs/STIL.md, Abschnitt 5.
///
/// Es gibt genau zwei Sätze: [light] (festgelegt) und [dark] (Entwurf).
/// Keine Farbe im Code erfinden – immer über diese Klasse gehen.
final class ErryColors {
  const ErryColors._({
    required this.rahmen,
    required this.flaeche,
    required this.karte,
    required this.text1,
    required this.text2,
    required this.text3,
    required this.linie,
    required this.hover,
    required this.glas,
    required this.glasStark,
    required this.glasDeckend,
    required this.glowRand,
    required this.schleier,
    required this.raster,
    required this.auswahl,
    required this.halo,
    required this.ueberfaellig,
    required this.markierung,
  });

  /// Seitenleiste, Topbar, Einstellungs-Panel.
  final Color rahmen;

  /// Board und Seiten.
  final Color flaeche;

  /// Aktiv-Karten und Eingabefelder.
  final Color karte;

  /// Haupttext, Titel, aktive Icons.
  final Color text1;

  /// Nebentext, Icons.
  final Color text2;

  /// Nur Platzhalter, Zähler, Metadaten – nie für Wichtiges.
  final Color text3;

  /// Haarlinien.
  final Color linie;

  /// Hover-Fläche.
  final Color hover;

  /// Füllung schwebender Elemente.
  final Color glas;

  /// Füllung von Dialogen und Schnellsuche.
  final Color glasStark;

  /// Glas ohne Blur (Rückfall bei Last oder „Transparenz reduzieren“).
  final Color glasDeckend;

  /// Lichtkante am Glas.
  final Color glowRand;

  /// Schleier hinter Dialogen.
  final Color schleier;

  /// Punkt-Raster auf dem Board.
  final Color raster;

  /// Auswahlrahmen, Griffe, Hilfslinien.
  final Color auswahl;

  /// Saum um Auswahl und Hilfslinien.
  final Color halo;

  /// Einzige Signalfarbe.
  final Color ueberfaellig;

  /// Textmarkierung in Text-Seiten.
  final Color markierung;

  /// Heller Modus (festgelegt).
  static const ErryColors light = ErryColors._(
    rahmen: Color(0xFFEFEFF1),
    flaeche: Color(0xFFFAFAF9),
    karte: Color(0xFFFFFFFF),
    text1: Color(0xFF1C1C1F),
    text2: Color(0xFF5C5C64),
    text3: Color(0xFF8D8D95),
    linie: Color(0x14000000), // Schwarz 8 %
    hover: Color(0x0D000000), // Schwarz 5 %
    glas: Color(0xA8FFFFFF), // Weiß 66 %
    glasStark: Color(0xCCFFFFFF), // Weiß 80 %
    glasDeckend: Color(0xF0FFFFFF), // Weiß 94 %
    glowRand: Color(0xF2FFFFFF), // Weiß 95 %
    schleier: Color(0x1A1C1C20), // #1C1C20 mit 10 %
    raster: Color(0x2E000000), // Schwarz 18 %
    auswahl: Color(0xFF1C1C1F),
    halo: Color(0xCCFFFFFF), // Weiß 80 %
    ueberfaellig: Color(0xFFC2483D),
    markierung: Color(0x241C1C1F), // text-1 mit 14 %
  );

  /// Dunkler Modus (Entwurf, noch visuell zu prüfen).
  static const ErryColors dark = ErryColors._(
    rahmen: Color(0xFF1E1E21),
    flaeche: Color(0xFF161618),
    karte: Color(0xFF2C2C30),
    text1: Color(0xFFECECEE),
    text2: Color(0xFFA4A4AC),
    text3: Color(0xFF6E6E76),
    linie: Color(0x14FFFFFF), // Weiß 8 %
    hover: Color(0x0FFFFFFF), // Weiß 6 %
    glas: Color(0x9E26262A), // #26262A mit 62 %
    glasStark: Color(0xC726262A), // #26262A mit 78 %
    glasDeckend: Color(0xF526262A), // #26262A mit 96 %
    glowRand: Color(0x1AFFFFFF), // Weiß 10 %
    schleier: Color(0x59000000), // Schwarz 35 %
    raster: Color(0x33FFFFFF), // Weiß 20 %
    auswahl: Color(0xFFA4A4AC), // wie text-2, nicht weiß (Feedback-Runde 1)
    halo: Color(0x66000000), // Schwarz 40 %
    ueberfaellig: Color(0xFFE0736A),
    markierung: Color(0x3DECECEE), // text-1 mit 24 %
  );
}

/// Die 8 gedämpften Projekt-Punkte aus docs/STIL.md, Abschnitt 5.
enum ProjektFarbe {
  ton(Color(0xFFC27B5C)),
  salbei(Color(0xFF8FA684)),
  petrol(Color(0xFF4F8A8B)),
  taube(Color(0xFF7F8FA6)),
  sand(Color(0xFFC9A86A)),
  rose(Color(0xFFC98A9B)),
  pflaume(Color(0xFF8C6A93)),
  graphit(Color(0xFF6E6E76));

  const ProjektFarbe(this.farbe);

  final Color farbe;
}
