import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'daten.dart';

enum Art { foto, pdf, text, notiz, form }

/// Ein BoardElement des Stress-Boards in Weltkoordinaten.
class BoardElement {
  BoardElement(this.id, this.art, this.rect, {this.index = 0, this.text});

  final int id;
  final Art art;
  final Rect rect;

  /// Foto-Nummer bzw. PDF-Seite.
  final int index;
  final String? text;

  /// Einmal gesetzter Text, wird nur noch gezeichnet (nicht neu gesetzt).
  ui.Paragraph? absatz;
}

/// Räumlicher Index als gleichmäßiges Raster: findet schnell, was im
/// sichtbaren Ausschnitt liegt (KONZEPT.md, 6).
class RasterIndex {
  RasterIndex(this.zelle);

  final double zelle;
  final Map<int, List<BoardElement>> _zellen = {};

  int _schluessel(int x, int y) => (x + 100000) * 200003 + (y + 100000);

  void einfuegen(BoardElement e) {
    final r = e.rect;
    for (
      var x = (r.left / zelle).floor();
      x <= (r.right / zelle).floor();
      x++
    ) {
      for (
        var y = (r.top / zelle).floor();
        y <= (r.bottom / zelle).floor();
        y++
      ) {
        _zellen.putIfAbsent(_schluessel(x, y), () => []).add(e);
      }
    }
  }

  /// Alle Elemente, die [bereich] schneiden, in Zeichenreihenfolge.
  List<BoardElement> suchen(Rect bereich) {
    final treffer = <BoardElement>{};
    final x0 = (bereich.left / zelle).floor();
    final x1 = (bereich.right / zelle).floor();
    final y0 = (bereich.top / zelle).floor();
    final y1 = (bereich.bottom / zelle).floor();
    // Bei sehr kleinem Zoom wären es zu viele Zellen – dann alles prüfen.
    if ((x1 - x0 + 1) * (y1 - y0 + 1) > 4000) {
      for (final liste in _zellen.values) {
        for (final e in liste) {
          if (e.rect.overlaps(bereich)) treffer.add(e);
        }
      }
    } else {
      for (var x = x0; x <= x1; x++) {
        for (var y = y0; y <= y1; y++) {
          final liste = _zellen[_schluessel(x, y)];
          if (liste == null) continue;
          for (final e in liste) {
            if (e.rect.overlaps(bereich)) treffer.add(e);
          }
        }
      }
    }
    return treffer.toList()..sort((a, b) => a.id.compareTo(b.id));
  }
}

/// Baut das Stress-Board: 300 Fotos, 80 PDF-Seiten, 620 Texte/Notizen/Formen
/// – zusammen 1000 Elemente.
class Szene {
  Szene() {
    final rnd = math.Random(42);
    var id = 0;
    // Fotos in einem Raster 20 × 15.
    for (var i = 0; i < Testdaten.fotos; i++) {
      final x = (i % 20) * 460.0;
      final y = (i ~/ 20) * 360.0;
      elemente.add(
        BoardElement(id++, Art.foto, Rect.fromLTWH(x, y, 400, 300), index: i),
      );
    }
    // PDF-Seiten rechts daneben, 10 × 8.
    for (var s = 0; s < Testdaten.pdfSeiten; s++) {
      final x = 9400 + (s % 10) * 900.0;
      final y = (s ~/ 10) * 660.0;
      elemente.add(
        BoardElement(id++, Art.pdf, Rect.fromLTWH(x, y, 840, 594), index: s),
      );
    }
    // Texte, Notizen und Formen verstreut darüber.
    for (var i = 0; i < 620; i++) {
      final x = rnd.nextDouble() * 18000;
      final y = rnd.nextDouble() * 5400;
      final art = Art.values[2 + i % 3];
      final rect = switch (art) {
        Art.text => Rect.fromLTWH(x, y, 260, 60),
        Art.notiz => Rect.fromLTWH(x, y, 160, 110),
        _ => Rect.fromLTWH(x, y, 120, 120),
      };
      elemente.add(
        BoardElement(
          id++,
          art,
          rect,
          text: art == Art.form ? null : 'Notiz ${i + 1}: Material prüfen',
        ),
      );
    }
    for (final e in elemente) {
      index.einfuegen(e);
      grenze = grenze == Rect.zero ? e.rect : grenze.expandToInclude(e.rect);
    }
  }

  final List<BoardElement> elemente = [];
  final RasterIndex index = RasterIndex(600);
  Rect grenze = Rect.zero;
}
