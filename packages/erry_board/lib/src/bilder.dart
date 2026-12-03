import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Bilder für das Board in Detailstufen (KONZEPT.md, 6): je nach Zoom wird
/// nur so groß dekodiert, wie das Bild auf dem Bildschirm gebraucht wird,
/// und alles zusammen bleibt unter einem festen Speicherbudget. Originale
/// werden nie direkt angezeigt.
class BildSpeicher extends ChangeNotifier {
  BildSpeicher({
    required this.laden,
    this.budget = 256 * 1024 * 1024,
    this.gleichzeitig = 2,
  });

  /// Liefert die Bytes einer Datei (null, wenn sie nicht zu bekommen ist).
  final Future<Uint8List?> Function(String datei) laden;

  /// Höchstens so viele Bytes dekodierte Bilder im Speicher.
  final int budget;

  /// So viele Bilder werden gleichzeitig dekodiert.
  final int gleichzeitig;

  /// Längere Seite in Bildschirmpixeln je Stufe.
  static const stufen = [256, 1024, 2048, 4096];

  /// Dekodierte Bilder; die Reihenfolge ist zugleich „zuletzt benutzt“.
  final _bilder = <String, _Eintrag>{};

  /// Wartende Aufträge; zuletzt gewünschte zuerst (das ist, was man sieht).
  final _warten = <String>{};

  /// Gerade in Arbeit: nicht doppelt anstellen.
  final _inArbeit = <String>{};
  int _belegt = 0;
  int _bild = 0;
  bool _entsorgt = false;

  /// Dateien, die sich nicht laden oder dekodieren ließen.
  final _kaputt = <String>{};
  final _wecker = <Timer>[];

  /// Belegter Speicher in Bytes (für Messungen).
  int get belegt => _belegt;

  /// Wird vom Maler zu Beginn jedes Bildes gerufen: Was in diesem Bild
  /// gebraucht wird, verdrängt das Budget nicht.
  void neuesBild() => _bild++;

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
    if (_kaputt.contains(datei)) return null;
    final stufe = stufeFuer(pixel);
    final passend = _holen('$datei|$stufe');
    if (passend != null) return passend;
    _anstellen('$datei|$stufe');
    ui.Image? kleiner;
    for (final s in stufen) {
      final b = _holen('$datei|$s');
      if (b == null) continue;
      if (s > stufe) return b;
      kleiner = b;
    }
    return kleiner;
  }

  /// Ist [datei] nicht zu laden (fehlt überall oder ist kein Bild)?
  bool kaputt(String datei) => _kaputt.contains(datei);

  ui.Image? _holen(String schluessel) {
    final e = _bilder.remove(schluessel);
    if (e == null) return null;
    e.zuletzt = _bild;
    _bilder[schluessel] = e;
    return e.bild;
  }

  void _anstellen(String schluessel) {
    if (_inArbeit.contains(schluessel)) return;
    _warten
      ..remove(schluessel)
      ..add(schluessel);
    // Was lange nicht mehr gewünscht wurde, ist aus dem Bild gescrollt.
    while (_warten.length > 64) {
      _warten.remove(_warten.first);
    }
    _weiter();
  }

  void _weiter() {
    while (_inArbeit.length < gleichzeitig &&
        _warten.isNotEmpty &&
        !_entsorgt) {
      final s = _warten.last;
      _warten.remove(s);
      _inArbeit.add(s);
      // Unabhängig von der Zone des Aufrufers (meist das Malen): Laden und
      // Dekodieren gehören keinem einzelnen Bild.
      Zone.root.run(
        () => _dekodieren(s).whenComplete(() {
          _inArbeit.remove(s);
          _weiter();
        }),
      );
    }
  }

  Future<void> _dekodieren(String schluessel) async {
    if (_bilder.containsKey(schluessel)) return;
    final trenner = schluessel.lastIndexOf('|');
    final datei = schluessel.substring(0, trenner);
    final stufe = int.parse(schluessel.substring(trenner + 1));
    if (_kaputt.contains(datei)) return;
    try {
      final bytes = await laden(datei);
      if (bytes == null) {
        _kaputt.add(datei);
        _kaputtVergessen(datei);
        return;
      }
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
      if (_entsorgt) {
        rahmen.image.dispose();
        return;
      }
      final b = rahmen.image;
      _bilder[schluessel] = _Eintrag(b, _bild);
      _belegt += b.width * b.height * 4;
      _verdraengen();
      notifyListeners();
    } on Object {
      _kaputt.add(datei);
      _kaputtVergessen(datei);
    }
  }

  /// Nach einer Weile neu versuchen (z. B. wenn das Drive wieder da ist).
  void _kaputtVergessen(String datei) {
    _wecker.add(
      Timer(const Duration(minutes: 1), () {
        if (_entsorgt || !_kaputt.remove(datei)) return;
        notifyListeners();
      }),
    );
  }

  void _verdraengen() {
    while (_belegt > budget) {
      final alt = _bilder.entries
          .where((e) => e.value.zuletzt < _bild)
          .firstOrNull;
      if (alt == null) return; // alles wird gerade gebraucht
      _bilder.remove(alt.key);
      _belegt -= alt.value.bild.width * alt.value.bild.height * 4;
      alt.value.bild.dispose();
    }
  }

  @override
  void dispose() {
    _entsorgt = true;
    for (final w in _wecker) {
      w.cancel();
    }
    for (final e in _bilder.values) {
      e.bild.dispose();
    }
    _bilder.clear();
    super.dispose();
  }
}

class _Eintrag {
  _Eintrag(this.bild, this.zuletzt);

  final ui.Image bild;
  int zuletzt;
}
