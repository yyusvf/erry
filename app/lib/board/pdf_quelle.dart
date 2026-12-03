import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

/// Größe einer PDF-Seite in Punkten (1/72 Zoll).
typedef SeitenGroesse = ({double breite, double hoehe});

/// Öffnet PDFs aus der Dateiablage und rendert Seiten oder Kacheln für den
/// PDF-Speicher des Boards (PHASE-2.md, Schritt 6). Hält die zuletzt
/// benutzten Dokumente offen.
class PdfQuelle {
  PdfQuelle(this.laden);

  /// Bytes einer Datei aus der Ablage (notfalls aus dem Drive).
  final Future<Uint8List?> Function(String datei) laden;

  static const _offenHoechstens = 4;
  final _offen = <String, Future<PdfDocument?>>{};
  static Future<bool>? _bereit;

  /// Startet die PDF-Bibliothek einmal; false, wenn sie fehlt (etwa in
  /// Widget-Tests).
  static Future<bool> _vorbereiten() => _bereit ??= pdfrxFlutterInitialize()
      .then((_) => true, onError: (Object _) => false);

  Future<PdfDocument?> _dokument(String datei) {
    final da = _offen.remove(datei);
    if (da != null) {
      _offen[datei] = da; // zuletzt benutzt
      return da;
    }
    // Wirft nie: Wer fehlt oder kaputt ist, bekommt null.
    final neu = () async {
      try {
        if (!await _vorbereiten()) return null;
        final bytes = await laden(datei);
        if (bytes == null) return null;
        return await PdfDocument.openData(bytes, sourceName: datei);
      } on Object {
        return null;
      }
    }();
    _offen[datei] = neu;
    if (_offen.length > _offenHoechstens) {
      final alt = _offen.keys.first;
      unawaited(_offen.remove(alt)!.then((d) => d?.dispose()));
    }
    return neu;
  }

  /// Passt zu `PdfRendern` in erry_board.
  Future<ui.Image?> rendern(
    String datei,
    int seite, {
    required int x,
    required int y,
    required int breite,
    required int hoehe,
    required int ganzBreite,
    required int ganzHoehe,
  }) async {
    final d = await _dokument(datei);
    if (d == null) {
      // Nicht offen halten: vielleicht kommt die Datei später aus dem Drive.
      unawaited(_offen.remove(datei));
      return null;
    }
    if (seite < 0 || seite >= d.pages.length) return null;
    final bild = await d.pages[seite].render(
      x: x,
      y: y,
      width: breite,
      height: hoehe,
      fullWidth: ganzBreite.toDouble(),
      fullHeight: ganzHoehe.toDouble(),
      backgroundColor: 0xFFFFFFFF,
    );
    if (bild == null) return null;
    try {
      return await bild.createImage();
    } finally {
      bild.dispose();
    }
  }

  void schliessen() {
    for (final d in _offen.values) {
      unawaited(d.then((x) => x?.dispose()));
    }
    _offen.clear();
  }

  /// Seitengrößen eines PDFs (zum Anlegen); null, wenn es keins ist.
  static Future<List<SeitenGroesse>?> seiten(Uint8List bytes) async {
    if (!await _vorbereiten()) return null;
    try {
      final d = await PdfDocument.openData(bytes);
      try {
        return [for (final p in d.pages) (breite: p.width, hoehe: p.height)];
      } finally {
        await d.dispose();
      }
    } on Object {
      return null;
    }
  }

  /// Fängt PDFs am Inhalt (beginnt mit „%PDF“) oder an der Endung.
  static bool istPdf(Uint8List bytes, String name) =>
      name.toLowerCase().endsWith('.pdf') ||
      (bytes.length > 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46);
}
