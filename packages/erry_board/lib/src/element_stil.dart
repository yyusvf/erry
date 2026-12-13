import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/painting.dart';

/// Stil-Werte der Board-Elemente (KONZEPT.md, 6; STIL.md, 9): Namen und
/// Standardwerte an einer Stelle, damit Zeichnen, Textfeld und
/// Einstellungs-Panel dasselbe meinen.
///
/// Die Namen sind Teil des Sync-Formats (`s.<name>`): nie umbenennen.
abstract final class ElementStil {
  /// Kennung einer mitgelieferten Schrift (`ErrySchriften`).
  static const schrift = 'schrift';
  static const schriftGroesse = 'schriftGroesse';
  static const gewicht = 'gewicht';
  static const textFarbe = 'textFarbe';
  static const zeilenabstand = 'zeilenabstand';
  static const zeichenabstand = 'zeichenabstand';

  /// `links`, `mitte`, `rechts`, `block`.
  static const ausrichtung = 'ausrichtung';

  /// `oben`, `mitte`, `unten`.
  static const vertikal = 'vertikal';
  static const innenabstand = 'innenabstand';

  /// Farbe als „#RRGGBB“; `keine` = ausdrücklich ohne.
  static const fuellung = 'fuellung';
  static const rahmenStaerke = 'rahmenStaerke';
  static const rahmenFarbe = 'rahmenFarbe';

  /// `linie`, `strich`, `punkt`.
  static const rahmenStil = 'rahmenStil';
  static const ecken = 'ecken';

  /// Linienenden (PHASE-4.md, 7): `keins`, `pfeil`, `punkt`, `strich`.
  static const anfang = 'anfang';
  static const ende = 'ende';

  /// Verbinder: Element am Anfang/Ende und wo es hängt (`mitte`, `oben`,
  /// `unten`, `links`, `rechts`); Verlauf `gerade` oder `winkel`.
  static const von = 'von';
  static const bis = 'bis';
  static const vonAnker = 'vonAnker';
  static const bisAnker = 'bisAnker';
  static const verlauf = 'verlauf';
  static const schatten = 'schatten';
  static const deckkraft = 'deckkraft';
  static const gesperrt = 'gesperrt';

  /// Größe einer Datei in Bytes (Datei-Karten).
  static const bytes = 'bytes';

  /// Link-Karten: Angaben der Seite (Open Graph) und ob sie geholt sind
  /// (`fertig`; fehlt, wird es beim Öffnen des Boards erneut versucht).
  static const titel = 'titel';
  static const beschreibung = 'beschreibung';
  static const linkStand = 'linkStand';

  /// Verknüpfte Drive-Dateien (PHASE-3.md, Schritt 5): Datei im Drive,
  /// deren Stand (Version), Pfad in „Meine Ablage“ (zum Öffnen über Google
  /// Drive für Desktop) und Adresse im Browser.
  static const driveId = 'driveId';
  static const driveStand = 'driveStand';
  static const drivePfad = 'drivePfad';
  static const driveLink = 'driveLink';

  /// Gehören zum Inhalt, nicht zum Aussehen: nie in Standards.
  static const nurInhalt = {
    'seite',
    'original',
    bytes,
    gesperrt,
    titel,
    beschreibung,
    linkStand,
    driveId,
    driveStand,
    drivePfad,
    driveLink,
    von,
    bis,
    vonAnker,
    bisAnker,
    punkte,
  };

  /// Freihand: Punkte als flache Liste x0, y0, x1, y1 … (0 bis 1 im
  /// Rechteck des Elements).
  static const punkte = 'punkte';

  static String anfangVon(BoardElement e) =>
      e.stil[anfang] as String? ?? 'keins';
  static String endeVon(BoardElement e) => e.stil[ende] as String? ?? 'keins';
  static String verlaufVon(BoardElement e) =>
      e.stil[verlauf] as String? ?? 'gerade';

  static const keine = 'keine';

  static double? _zahl(BoardElement e, String k) =>
      (e.stil[k] as num?)?.toDouble();

  // ---- Welche Einstellungen eine Art hat ----

  static bool hatText(BoardElement e) =>
      e.art == ElementArt.text || e.art == ElementArt.notiz;

  static bool istLinie(BoardElement e) =>
      e.art == ElementArt.form && e.inhalt == 'linie';

  static bool hatFuellung(BoardElement e) =>
      hatText(e) ||
      e.art == ElementArt.rahmen ||
      (e.art == ElementArt.form && !istLinie(e));

  static bool hatEcken(BoardElement e) => switch (e.art) {
    ElementArt.form => e.inhalt != 'ellipse' && e.inhalt != 'linie',
    ElementArt.pdf ||
    ElementArt.rahmen ||
    ElementArt.gruppe ||
    ElementArt.freihand => false,
    _ => true,
  };

  // ---- Werte mit Standard ----

  static double schriftGroesseVon(BoardElement e) =>
      _zahl(e, schriftGroesse) ??
      (e.art == ElementArt.notiz
          ? ErryBoard.notizSchrift
          : ErryBoard.textSchrift);

  static ErrySchrift schriftVon(BoardElement e) =>
      ErrySchriften.von(e.stil[schrift]);

  /// Gewicht, begrenzt auf den Bereich der Schrift.
  static double gewichtVon(BoardElement e) {
    final s = schriftVon(e);
    return (_zahl(e, gewicht) ?? 400).clamp(s.gewichtMin, s.gewichtMax);
  }

  static double zeilenabstandVon(BoardElement e) =>
      _zahl(e, zeilenabstand) ?? ErryBoard.zeilenabstand;

  static double zeichenabstandVon(BoardElement e) =>
      _zahl(e, zeichenabstand) ?? 0;

  static String ausrichtungVon(BoardElement e) =>
      e.stil[ausrichtung] as String? ?? 'links';

  static TextAlign textAusrichtung(BoardElement e) =>
      switch (ausrichtungVon(e)) {
        'mitte' => TextAlign.center,
        'rechts' => TextAlign.right,
        'block' => TextAlign.justify,
        _ => TextAlign.left,
      };

  static String vertikalVon(BoardElement e) =>
      e.stil[vertikal] as String? ?? 'oben';

  /// 0 oben, 0,5 mittig, 1 unten.
  static double vertikalFaktor(BoardElement e) => switch (vertikalVon(e)) {
    'mitte' => 0.5,
    'unten' => 1,
    _ => 0,
  };

  static double innenabstandVon(BoardElement e) =>
      _zahl(e, innenabstand) ??
      (e.art == ElementArt.notiz ? ErryBoard.notizInnen : 0);

  /// Füllung oder null (ohne).
  static Color? fuellungVon(BoardElement e) {
    final w = e.stil[fuellung];
    if (w == keine) return null;
    if (w is String && w.startsWith('#')) return farbe(w);
    return switch (e.art) {
      ElementArt.notiz => ErryBoard.notizFarben.first,
      ElementArt.rahmen => ErryBoard.rahmenFlaeche,
      _ => null,
    };
  }

  static double rahmenStaerkeVon(BoardElement e) =>
      _zahl(e, rahmenStaerke) ??
      switch (e.art) {
        ElementArt.form => ErryBoard.formRahmen,
        ElementArt.freihand => ErryBoard.stiftStaerke,
        _ => 0,
      };

  static Color rahmenFarbeVon(BoardElement e, ErryColors f) =>
      farbe(e.stil[rahmenFarbe]) ??
      (e.art == ElementArt.freihand ? f.text1 : f.text2);

  static String rahmenStilVon(BoardElement e) =>
      e.stil[rahmenStil] as String? ?? 'linie';

  static double eckenVon(BoardElement e) =>
      _zahl(e, ecken) ??
      switch (e.art) {
        ElementArt.notiz => ErryBoard.notizRadius,
        ElementArt.datei || ElementArt.link => ErryBoard.dateiEcken,
        _ => 0,
      };

  static bool schattenVon(BoardElement e) =>
      e.stil[schatten] as bool? ??
      (e.art == ElementArt.notiz ||
          e.art == ElementArt.datei ||
          e.art == ElementArt.link);

  // ---- Link-Karten ----

  /// Adresse kurz: Host ohne „www.“ („archdaily.com“); sonst der Inhalt.
  static String adresseVon(BoardElement e) {
    final u = Uri.tryParse(e.inhalt.trim());
    final host = u?.host ?? '';
    if (host.isEmpty) return e.inhalt.trim();
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  static String titelVon(BoardElement e) =>
      (e.stil[titel] as String? ?? '').trim();

  // ---- Datei-Karten ----

  /// Formatkürzel aus dem Dateinamen („DWG“), höchstens fünf Zeichen.
  static String formatVon(BoardElement e) {
    final i = e.inhalt.lastIndexOf('.');
    if (i < 0 || i == e.inhalt.length - 1) return 'DATEI';
    final f = e.inhalt.substring(i + 1).toUpperCase();
    return f.length > 5 ? f.substring(0, 5) : f;
  }

  /// Dateigröße lesbar: „840 KB“, „2,4 MB“; leer, wenn unbekannt.
  static bool verknuepft(BoardElement e) => e.stil[driveId] is String;

  /// Zweite Zeile einer Datei-Karte: Größe, bei verknüpften „Drive ↗“.
  static String dateiZeileVon(BoardElement e) => [
    groesseVon(e),
    if (verknuepft(e)) 'Drive ↗',
  ].where((t) => t.isNotEmpty).join(' · ');

  static String groesseVon(BoardElement e) {
    final b = (e.stil[bytes] as num?)?.toDouble();
    return b == null ? '' : groesseText(b);
  }

  /// „2,4 MB“.
  static String groesseText(num bytes) {
    final b = bytes.toDouble();
    String zahl(double v) =>
        (v < 10 ? v.toStringAsFixed(1) : v.round().toString()).replaceAll(
          '.',
          ',',
        );
    if (b < 1024) return '${b.round()} B';
    if (b < 1024 * 1024) return '${zahl(b / 1024)} KB';
    if (b < 1024 * 1024 * 1024) return '${zahl(b / 1024 / 1024)} MB';
    return '${zahl(b / 1024 / 1024 / 1024)} GB';
  }

  static double deckkraftVon(BoardElement e) =>
      (_zahl(e, deckkraft) ?? 1).clamp(0, 1);

  static bool gesperrtVon(BoardElement e) => e.stil[gesperrt] == true;

  static Color textFarbeVon(BoardElement e, ErryColors f) =>
      farbe(e.stil[textFarbe]) ??
      (e.art == ElementArt.notiz ? ErryBoard.notizText : f.text1);

  /// Farbe aus „#RRGGBB“ oder „#AARRGGBB“; sonst null.
  static Color? farbe(Object? wert) {
    if (wert is! String || !wert.startsWith('#')) return null;
    final h = wert.substring(1);
    if (h.length != 6 && h.length != 8) return null;
    final v = int.tryParse(h, radix: 16);
    if (v == null) return null;
    return h.length == 6 ? Color(0xFF000000 | v) : Color(v);
  }

  /// „#RRGGBB“ (ohne Deckkraft) für eine Farbe.
  static String hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
