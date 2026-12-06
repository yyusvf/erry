// Private Felder mit öffentlichen benannten Parametern.
// ignore_for_file: prefer_initializing_formals
import 'dart:math' as math;

import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

/// Blick auf das Board: wo der Ursprung auf dem Bildschirm liegt ([pan])
/// und wie groß (Zoom 1 = 100 %).
class Kamera extends ChangeNotifier {
  Kamera({Offset pan = Offset.zero, double zoom = 1})
    : _pan = pan,
      _zoom = begrenzen(zoom);

  Offset _pan;
  double _zoom;

  Offset get pan => _pan;
  double get zoom => _zoom;

  static double begrenzen(double z) =>
      z.clamp(ErryBoard.zoomMin, ErryBoard.zoomMax).toDouble();

  void setzen(Offset pan, double zoom) {
    _pan = pan;
    _zoom = begrenzen(zoom);
    notifyListeners();
  }

  /// Bildschirmpunkt → Board-Punkt.
  Offset bildZuWelt(Offset p) => (p - _pan) / _zoom;

  /// Board-Punkt → Bildschirmpunkt.
  Offset weltZuBild(Offset p) => p * _zoom + _pan;

  /// Sichtbarer Ausschnitt des Boards bei Bildschirmgröße [groesse].
  Rect sichtbar(Size groesse) => Rect.fromPoints(
    bildZuWelt(Offset.zero),
    bildZuWelt(groesse.bottomRight(Offset.zero)),
  );

  void schieben(Offset delta) {
    if (delta == Offset.zero) return;
    _pan += delta;
    notifyListeners();
  }

  /// Zoomt um [faktor], der Board-Punkt unter [punkt] bleibt stehen.
  void zoomUm(Offset punkt, double faktor) => zoomAuf(punkt, _zoom * faktor);

  /// Zoomt auf [ziel], der Board-Punkt unter [punkt] bleibt stehen.
  void zoomAuf(Offset punkt, double ziel) {
    final neu = begrenzen(ziel);
    if (neu == _zoom) return;
    final welt = bildZuWelt(punkt);
    _zoom = neu;
    _pan = punkt - welt * neu;
    notifyListeners();
  }

  /// Kamera, die [inhalt] mit Rand in [groesse] zeigt (höchstens 100 %).
  static (Offset, double) eingepasst(
    Rect inhalt,
    Size groesse, {
    double rand = ErryBoard.einpassenRand,
  }) {
    final b = math.max(groesse.width - 2 * rand, 1.0);
    final h = math.max(groesse.height - 2 * rand, 1.0);
    final z = begrenzen(
      math.min(
        1,
        math.min(b / math.max(inhalt.width, 1), h / math.max(inhalt.height, 1)),
      ),
    );
    final mitte = groesse.center(Offset.zero);
    return (mitte - inhalt.center * z, z);
  }

  /// Nächste Tastatur-Stufe nach oben bzw. unten.
  static double naechsteStufe(double zoom, {required bool groesser}) {
    const stufen = ErryBoard.zoomStufen;
    if (groesser) {
      return stufen.firstWhere(
        (s) => s > zoom + 0.001,
        orElse: () => stufen.last,
      );
    }
    return stufen.lastWhere(
      (s) => s < zoom - 0.001,
      orElse: () => stufen.first,
    );
  }
}
