import 'package:erry_core/erry_core.dart';
import 'package:flutter/rendering.dart';

import 'auswahl.dart';
import 'auswahl_maler.dart';
import 'bearbeiten.dart';
import 'element_stil.dart';
import 'kamera.dart';
import 'szene.dart';

enum _Modus { keiner, verschieben, groesse, drehen, lasso }

/// Zeiger-Bedienung mit dem Auswahl-Werkzeug (PHASE-2.md, Schritt 4):
/// auswählen, verschieben, Größe ändern, drehen, Lasso. Zeigt während des
/// Ziehens eine Vorschau und liefert beim Loslassen eine Operation.
class AuswahlBedienung {
  AuswahlBedienung(this.szene, this.auswahl, this.kamera);

  final Szene szene;
  final Auswahl auswahl;
  final Kamera kamera;

  /// Fangbereich der Griffe auf dem Bildschirm.
  static const fang = 7.0;

  _Modus _modus = _Modus.keiner;
  Griff? _griff;
  Offset _startWelt = Offset.zero;
  List<BoardElement> _start = const [];
  Set<String> _vorLasso = const {};

  /// Griff unter dem Bildschirmpunkt [bild], oder null.
  Griff? griffAmPunkt(Offset bild) {
    final elemente = [for (final id in auswahl.ids) ?szene.element(id)];
    for (final (g, p) in griffeAufBild(elemente, kamera).reversed) {
      if ((p - bild).distance <= fang) return g;
    }
    return null;
  }

  /// Zeiger gedrückt (nur Hauptknopf, Auswahl-Werkzeug).
  void druck(Offset bild, {required bool umschalt}) {
    final welt = kamera.bildZuWelt(bild);
    _startWelt = welt;
    final g = griffAmPunkt(bild);
    if (g != null) {
      _modus = g == Griff.drehen ? _Modus.drehen : _Modus.groesse;
      _griff = g;
      _start = _ausgewaehlt();
      return;
    }
    final treffer = szene.amPunkt(welt, toleranz: 4 / kamera.zoom);
    if (treffer != null) {
      if (umschalt) {
        auswahl.umschalten(treffer.id);
      } else if (!auswahl.enthaelt(treffer.id)) {
        auswahl.setzen({treffer.id});
      }
      // Gesperrtes bleibt liegen; der Rest der Auswahl bewegt sich.
      _start = [
        for (final e in _ausgewaehlt())
          if (!ElementStil.gesperrtVon(e)) e,
      ];
      _modus = auswahl.enthaelt(treffer.id) && _start.isNotEmpty
          ? _Modus.verschieben
          : _Modus.keiner;
      return;
    }
    if (!umschalt) auswahl.leeren();
    _vorLasso = auswahl.ids;
    _modus = _Modus.lasso;
  }

  List<BoardElement> _ausgewaehlt() => [
    for (final e in szene.elemente)
      if (auswahl.enthaelt(e.id)) ?szene.gespeichert(e.id),
  ];

  /// Zeiger bewegt, nachdem er sich weit genug vom Startpunkt entfernt hat.
  void bewegung(Offset bild, {required bool umschalt}) {
    final welt = kamera.bildZuWelt(bild);
    switch (_modus) {
      case _Modus.keiner:
        return;
      case _Modus.lasso:
        final r = Rect.fromPoints(_startWelt, welt);
        auswahl
          ..lasso = r
          ..setzen({..._vorLasso, for (final e in szene.innerhalb(r)) e.id});
      case _Modus.verschieben:
        final d = welt - _startWelt;
        szene.vorschau([
          for (final e in _start) _mit(e, {'x': e.x + d.dx, 'y': e.y + d.dy}),
        ]);
      case _Modus.groesse:
        final g = _griff!;
        if (_start.length == 1) {
          final e = _start.single;
          szene.vorschau([
            _mit(
              e,
              groesseAendern(
                e,
                g,
                welt,
                // Bilder und PDFs bleiben proportional, außer mit Umschalt.
                proportional:
                    e.art == ElementArt.bild || e.art == ElementArt.pdf
                    ? !umschalt
                    : umschalt,
              ),
            ),
          ]);
        } else {
          final neu = gruppeSkalieren(_start, g, welt, proportional: umschalt);
          szene.vorschau([for (final e in _start) _mit(e, neu[e.id]!)]);
        }
      case _Modus.drehen:
        final e = _start.single;
        szene.vorschau([
          _mit(e, {
            'drehung': neueDrehung(e, _startWelt, welt, einrasten: umschalt),
          }),
        ]);
    }
  }

  /// Zeiger losgelassen: die Operation zum Speichern (oder null).
  BoardOperation? los({required bool bewegt}) {
    final modus = _modus;
    _modus = _Modus.keiner;
    auswahl.lasso = null;
    if (!bewegt || modus == _Modus.keiner || modus == _Modus.lasso) {
      szene.vorschauEnde();
      return null;
    }
    final name = switch (modus) {
      _Modus.verschieben => 'Verschieben',
      _Modus.drehen => 'Drehen',
      _ => 'Größe ändern',
    };
    final op = BoardOperation.aendern(name, _start, (e) {
      final neu = szene.element(e.id)!.felder;
      return {
        for (final k in ['x', 'y', 'breite', 'hoehe', 'drehung'])
          if (neu[k] != e.felder[k]) k: neu[k],
      };
    });
    if (op.leer) {
      szene.vorschauEnde();
      return null;
    }
    szene.vorschauBisZumNaechstenStand();
    return op;
  }

  void abbrechen() {
    _modus = _Modus.keiner;
    auswahl.lasso = null;
    szene.vorschauEnde();
  }

  static BoardElement _mit(BoardElement e, Map<String, Object?> f) =>
      BoardElement.ausFeldern(e.id, {...e.felder, ...f});

  /// Passender Mauszeiger über einem Griff.
  static MouseCursor zeigerFuer(Griff? g) => switch (g) {
    Griff.obenLinks ||
    Griff.untenRechts => SystemMouseCursors.resizeUpLeftDownRight,
    Griff.obenRechts ||
    Griff.untenLinks => SystemMouseCursors.resizeUpRightDownLeft,
    Griff.oben || Griff.unten => SystemMouseCursors.resizeUpDown,
    Griff.links || Griff.rechts => SystemMouseCursors.resizeLeftRight,
    Griff.drehen => SystemMouseCursors.grab,
    Griff.linienStart || Griff.linienEnde => SystemMouseCursors.precise,
    null => MouseCursor.defer,
  };
}
