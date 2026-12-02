import 'package:flutter/painting.dart';

/// Räumlicher Index (KONZEPT.md, 6): teilt das Board in Zellen, damit nur
/// Sichtbares gezeichnet und Klicks schnell zugeordnet werden.
class RasterIndex {
  RasterIndex({this.zelle = 512});

  final double zelle;
  final Map<(int, int), Set<String>> _zellen = {};
  final Map<String, Rect> _umrisse = {};

  int get anzahl => _umrisse.length;

  Iterable<(int, int)> _zellenVon(Rect r) sync* {
    final x0 = (r.left / zelle).floor();
    final x1 = (r.right / zelle).floor();
    final y0 = (r.top / zelle).floor();
    final y1 = (r.bottom / zelle).floor();
    for (var x = x0; x <= x1; x++) {
      for (var y = y0; y <= y1; y++) {
        yield (x, y);
      }
    }
  }

  void setzen(String id, Rect umriss) {
    final alt = _umrisse[id];
    if (alt == umriss) return;
    if (alt != null) entfernen(id);
    _umrisse[id] = umriss;
    for (final z in _zellenVon(umriss)) {
      _zellen.putIfAbsent(z, () => {}).add(id);
    }
  }

  void entfernen(String id) {
    final alt = _umrisse.remove(id);
    if (alt == null) return;
    for (final z in _zellenVon(alt)) {
      final s = _zellen[z];
      s?.remove(id);
      if (s != null && s.isEmpty) _zellen.remove(z);
    }
  }

  /// Alle Einträge, deren Umriss [bereich] berührt (ungeordnet).
  Set<String> suchen(Rect bereich) {
    final aus = <String>{};
    for (final z in _zellenVon(bereich)) {
      for (final id in _zellen[z] ?? const <String>{}) {
        if (_umrisse[id]!.overlaps(bereich)) aus.add(id);
      }
    }
    return aus;
  }

  Rect? umriss(String id) => _umrisse[id];
}
