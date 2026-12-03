import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'grafik_speicher.dart';

/// Bilder für das Board in Detailstufen (KONZEPT.md, 6): je nach Zoom wird
/// nur so groß dekodiert, wie das Bild auf dem Bildschirm gebraucht wird,
/// und alles zusammen bleibt unter einem festen Speicherbudget. Originale
/// werden nie direkt angezeigt.
class BildSpeicher extends GrafikSpeicher {
  BildSpeicher({
    required this.laden,
    super.budget = 256 * 1024 * 1024,
    super.gleichzeitig,
  });

  /// Liefert die Bytes einer Datei (null, wenn sie nicht zu bekommen ist).
  final Future<Uint8List?> Function(String datei) laden;

  /// Längere Seite in Bildschirmpixeln je Stufe.
  static const stufen = [256, 1024, 2048, 4096];

  static int stufeFuer(double pixel) {
    for (final s in stufen) {
      if (s >= pixel) return s;
    }
    return stufen.last;
  }

  /// Das beste schon geladene Bild für [datei], wenn es auf dem Bildschirm
  /// [pixel] Pixel lang ist (längere Seite). Fehlt die passende Stufe, wird
  /// sie nachgeladen und bis dahin eine andere gezeigt (lieber größer,
  /// sonst kleiner); ganz ohne: null (der Maler zeigt eine Fläche).
  ui.Image? bild(String datei, double pixel) {
    if (kaputt(datei)) return null;
    final stufe = stufeFuer(pixel);
    final passend = vorhanden('$datei|$stufe');
    if (passend != null) return passend;
    anstellen('$datei|$stufe');
    ui.Image? kleiner;
    for (final s in stufen) {
      final b = vorhanden('$datei|$s');
      if (b == null) continue;
      if (s > stufe) return b;
      kleiner = b;
    }
    return kleiner;
  }

  @override
  Future<ui.Image?> erzeugen(String schluessel) async {
    final trenner = schluessel.lastIndexOf('|');
    final datei = schluessel.substring(0, trenner);
    final stufe = int.parse(schluessel.substring(trenner + 1));
    final bytes = await laden(datei);
    if (bytes == null) return null;
    final puffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(
      puffer,
      getTargetSize: (b, h) {
        if (math.max(b, h) <= stufe) return const ui.TargetImageSize();
        return b >= h
            ? ui.TargetImageSize(width: stufe)
            : ui.TargetImageSize(height: stufe);
      },
    );
    final rahmen = await codec.getNextFrame();
    codec.dispose();
    return rahmen.image;
  }
}
