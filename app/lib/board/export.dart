import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:erry_board/erry_board.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as im;
import 'package:pdf/pdf.dart';

/// Export von Rahmen als PDF, PNG oder JPG (PHASE-4.md, Schritt 4).
///
/// PDF: Jede Seite ist ein Rahmen, 1 Board-Punkt = 1 Druckpunkt. Bilder
/// ohne Rahmen, Schatten, Ecken und Drehung kommen in Originalauflösung
/// hinein, alles andere wird einzeln in Druckauflösung ([dpi]) gerastert –
/// so sieht es genau aus wie in Erry (Errys Schriften sind variabel und
/// lassen sich im PDF nicht mit ihrem Gewicht einbetten). Texte liegen
/// zusätzlich unsichtbar darüber, damit das PDF durchsuchbar bleibt.
class RahmenExport {
  RahmenExport({
    required this.bilder,
    required this.pdfs,
    required this.vorschauen,
    required this.dateiLesen,
  });

  final BildSpeicher bilder;
  final PdfSpeicher pdfs;
  final BildSpeicher vorschauen;
  final Future<Uint8List?> Function(String datei) dateiLesen;

  final _texte = TextSpeicher(groesse: 200);

  /// Druckauflösung für gerasterte Elemente im PDF.
  static const dpi = 300.0;

  /// Höchstens so viele Pixel pro gerastertem Bild (Speicher); größere
  /// Elemente werden mit etwas geringerer Auflösung gerastert.
  static const hoechstensPixel = 48e6;

  /// Alle Teile eines Rahmens in Zeichenreihenfolge (ohne Gruppen).
  static List<BoardElement> inhalt(Szene s, BoardElement rahmen) => [
    for (final e in s.elemente)
      if (s.rahmenVon(e.id) == rahmen.id && !e.istGruppe && s.sichtbarIst(e.id))
        e,
  ];

  /// Ein PDF mit einer Seite je Rahmen.
  Future<Uint8List> pdf(Szene s, List<BoardElement> rahmen) async {
    final doc = _dok = PdfDocument();
    final schrift = PdfFont.helvetica(doc);
    for (final r in rahmen) {
      final seite = PdfPage(doc, pageFormat: PdfPageFormat(r.breite, r.hoehe));
      final g = seite.getGraphics();
      final hoehe = r.hoehe;
      // PDF zählt von unten links.
      PdfRect ort(Rect x) =>
          PdfRect(x.left - r.x, hoehe - (x.bottom - r.y), x.width, x.height);
      final grund = ElementStil.fuellungVon(r);
      if (grund != null) {
        g
          ..setFillColor(PdfColor.fromInt(grund.toARGB32()))
          ..drawBox(PdfRect(0, 0, r.breite, r.hoehe))
          ..fillPath();
      }
      for (final e in inhalt(s, r)) {
        final original = await _original(doc, e);
        if (original != null) {
          final o = ort(e.rechteck);
          g.drawImage(original, o.left, o.bottom, o.width, o.height);
        } else {
          final bereich = _bereich(e);
          final bild = await _rastern(e, bereich);
          if (bild != null) {
            final o = ort(bereich);
            g.drawImage(bild, o.left, o.bottom, o.width, o.height);
          }
        }
        if (ElementStil.hatText(e)) {
          _unsichtbarerText(
            g,
            schrift,
            e,
            (p) => Offset(p.dx - r.x, hoehe - (p.dy - r.y)),
          );
        }
      }
    }
    return Uint8List.fromList(await doc.save());
  }

  /// Ein Rahmen als PNG oder JPG mit [dpiBild] (72 = Bildschirmgröße).
  Future<Uint8List?> bild(
    Szene s,
    BoardElement rahmen, {
    required double dpiBild,
    required bool jpg,
  }) async {
    final teile = Szene()..aktualisieren([rahmen, ...inhalt(s, rahmen)]);
    final skala = skalaFuer(rahmen.rechteck.size, dpiBild);
    final b = await _malen(teile, rahmen.rechteck, skala);
    try {
      if (!jpg) {
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        return png?.buffer.asUint8List();
      }
      final roh = await b.toByteData();
      if (roh == null) return null;
      final bild = im.Image.fromBytes(
        width: b.width,
        height: b.height,
        bytes: roh.buffer,
        numChannels: 4,
      );
      return im.encodeJpg(bild, quality: 92);
    } finally {
      b.dispose();
    }
  }

  /// Maßstab für [groesse] (Punkte) bei [dpiZiel], begrenzt auf
  /// [hoechstensPixel].
  static double skalaFuer(Size groesse, double dpiZiel) {
    final wunsch = dpiZiel / 72;
    final flaeche = groesse.width * groesse.height;
    if (flaeche <= 0) return wunsch;
    return math.min(wunsch, math.sqrt(hoechstensPixel / flaeche));
  }

  /// Pixelgröße eines Bild-Exports (für die Anzeige im Dialog).
  static Size pixelFuer(Size groesse, double dpiZiel) {
    final s = skalaFuer(groesse, dpiZiel);
    return Size(
      (groesse.width * s).roundToDouble(),
      (groesse.height * s).roundToDouble(),
    );
  }

  /// Schlichte Bilder (ungedreht, ohne Rahmen, Schatten, Ecken, Deckkraft)
  /// in Originalauflösung; sonst null.
  Future<PdfImage?> _original(PdfDocument doc, BoardElement e) async {
    final datei = e.datei;
    if (e.art != ElementArt.bild ||
        datei == null ||
        e.drehung != 0 ||
        ElementStil.rahmenStaerkeVon(e) > 0 ||
        ElementStil.schattenVon(e) ||
        ElementStil.eckenVon(e) > 0 ||
        ElementStil.deckkraftVon(e) < 1) {
      return null;
    }
    final bytes = await dateiLesen(datei);
    if (bytes == null) return null;
    try {
      if (im.JpegDecoder().isValidFile(bytes)) {
        // Hochkant fotografierte JPEGs drehen sich nur über EXIF; das
        // beachtet nicht jedes PDF-Programm. Dann lieber rastern.
        final exif = im.decodeJpgExif(bytes);
        final lage = exif?.imageIfd.orientation;
        if (lage != null && lage != 1) return null;
        return PdfImage.jpeg(doc, image: bytes);
      }
      if (im.PngDecoder().isValidFile(bytes)) {
        return PdfImage.file(doc, bytes: bytes);
      }
    } on Object {
      return null;
    }
    return null;
  }

  /// Fläche eines Elements samt Rahmenlinie und Schatten.
  static Rect _bereich(BoardElement e) {
    final rand =
        ElementStil.rahmenStaerkeVon(e) +
        (ElementStil.schattenVon(e)
            ? ErryBoard.schatten.map((s) => s.$1).fold(0.0, math.max)
            : 0) +
        2;
    return e.umriss.inflate(rand);
  }

  Future<PdfImage?> _rastern(BoardElement e, Rect bereich) async {
    final skala = skalaFuer(bereich.size, dpi);
    final b = await _malen(Szene()..aktualisieren([e]), bereich, skala);
    try {
      final roh = await b.toByteData();
      if (roh == null) return null;
      return _pdfBild(roh.buffer.asUint8List(), b.width, b.height);
    } finally {
      b.dispose();
    }
  }

  /// Das PDF, das gerade entsteht.
  PdfDocument? _dok;
  PdfImage _pdfBild(Uint8List rgba, int w, int h) =>
      PdfImage(_dok!, image: rgba, width: w, height: h);

  /// Zeichnet [s] im [bereich] mit [skala] Pixeln pro Punkt. Wartet, bis
  /// Bilder und PDF-Seiten in der nötigen Auflösung geladen sind.
  Future<ui.Image> _malen(Szene s, Rect bereich, double skala) async {
    final w = math.max(1, (bereich.width * skala).ceil());
    final h = math.max(1, (bereich.height * skala).ceil());
    final kamera = Kamera(pan: -bereich.topLeft * skala, zoom: skala);
    final speicher = [bilder, pdfs, vorschauen];
    for (var runde = 0; ; runde++) {
      final rec = ui.PictureRecorder();
      BoardMaler(
        szene: s,
        kamera: kamera,
        farben: ErryColors.light,
        texte: _texte,
        raster: false,
        export: true,
        bilder: bilder,
        pdfs: pdfs,
        vorschauen: vorschauen,
      ).paint(Canvas(rec), Size(w.toDouble(), h.toDouble()));
      final bild = rec.endRecording();
      if (speicher.every((x) => x.ruhig) || runde >= 30) {
        final fertig = await bild.toImage(w, h);
        bild.dispose();
        return fertig;
      }
      bild.dispose();
      final bis = DateTime.now().add(const Duration(seconds: 20));
      while (!speicher.every((x) => x.ruhig) && DateTime.now().isBefore(bis)) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    }
  }

  /// Text unsichtbar über das Bild legen (zum Suchen und Kopieren).
  void _unsichtbarerText(
    PdfGraphics g,
    PdfFont schrift,
    BoardElement e,
    Offset Function(Offset) nachPdf,
  ) {
    if (e.inhalt.trim().isEmpty) return;
    final bereich = textBereich(e);
    final stil = elementSchrift(e, ErryColors.light);
    final tp = TextPainter(
      text: TextSpan(text: e.inhalt, style: stil),
      textAlign: ElementStil.textAusrichtung(e),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: math.max(bereich.width, 1));
    final oben =
        bereich.top +
        (bereich.height - tp.height) * ElementStil.vertikalFaktor(e);
    final groesse = ElementStil.schriftGroesseVon(e);
    for (final z in tp.computeLineMetrics()) {
      final pos = tp.getPositionForOffset(Offset(z.left + 1, z.baseline - 1));
      final grenze = tp.getLineBoundary(pos);
      final zeile = _winAnsi(
        e.inhalt.substring(grenze.start, grenze.end).trimRight(),
      );
      if (zeile.trim().isEmpty) continue;
      final p = nachPdf(Offset(bereich.left + z.left, oben + z.baseline));
      try {
        g.drawString(
          schrift,
          groesse,
          zeile,
          p.dx,
          p.dy,
          mode: PdfTextRenderingMode.invisible,
        );
      } on Object {
        // Zeichen, die die Standardschrift nicht kennt: Zeile auslassen.
      }
    }
    tp.dispose();
  }

  /// Nur Zeichen, die die PDF-Standardschrift kennt.
  static String _winAnsi(String s) => String.fromCharCodes([
    for (final c
        in s
            .replaceAll(RegExp('[–—]'), '-')
            .replaceAll(RegExp('[„“”]'), '"')
            .replaceAll(RegExp('[‚‘’]'), "'")
            .runes)
      (c >= 0x20 && c < 0x7F) || (c >= 0xA0 && c <= 0xFF) ? c : 0x20,
  ]);
}
