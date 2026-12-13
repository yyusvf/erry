import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/rendering.dart';

import 'auswahl.dart';
import 'auswahl_maler.dart';
import 'bearbeiten.dart';
import 'einrasten.dart';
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

  /// Bildschirmgröße der Ansicht; die Kandidaten fürs Einrasten sind die
  /// sichtbaren Elemente (ohne Größe: alle).
  Size groesse = Size.zero;

  /// Umrisse der anderen sichtbaren Elemente, beim Drücken gemerkt.
  List<Rect> _andere = const [];

  void _andereMerken() {
    final bereich = groesse.isEmpty ? null : kamera.sichtbar(groesse);
    final ids = auswahl.ids;
    _andere = [
      for (final e
          in bereich == null ? szene.elemente : szene.sichtbar(bereich))
        if (!ids.contains(e.id)) e.umriss,
    ];
  }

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
      _andereMerken();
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
      if (_modus == _Modus.verschieben) _andereMerken();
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
  /// Mit [einrasten] (Standard; ⌘ hält es kurz an) rasten Kanten und Mitten
  /// an Nachbarn ein (PHASE-4.md, Schritt 1).
  void bewegung(Offset bild, {required bool umschalt, bool einrasten = true}) {
    var welt = kamera.bildZuWelt(bild);
    final fang = ErryBoard.einrastFang / kamera.zoom;
    switch (_modus) {
      case _Modus.keiner:
        return;
      case _Modus.lasso:
        final r = Rect.fromPoints(_startWelt, welt);
        auswahl
          ..lasso = r
          ..setzen({..._vorLasso, for (final e in szene.innerhalb(r)) e.id});
      case _Modus.verschieben:
        var d = welt - _startWelt;
        if (einrasten) {
          final u = umrissVon(_start)!.shift(d);
          final e = einrastenAn(
            bewegt: u,
            xs: [u.left, u.center.dx, u.right],
            ys: [u.top, u.center.dy, u.bottom],
            andere: _andere,
            fang: fang,
            abstaende: true,
          );
          d += e.versatz;
          auswahl.eingerastet = e;
        } else {
          auswahl.eingerastet = Eingerastet.keins;
        }
        szene.vorschau([
          for (final e in _start) _mit(e, {'x': e.x + d.dx, 'y': e.y + d.dy}),
        ]);
      case _Modus.groesse:
        final g = _griff!;
        // Gezogene Kante einrasten (nur ungedrehte, keine Linien).
        final gerade = _start.every((e) => e.drehung == 0);
        {
          final ein = einrasten && gerade
              ? einrastenAn(
                  bewegt: Rect.fromCenter(center: welt, width: 0, height: 0),
                  xs: [if (g.fx != 0) welt.dx],
                  ys: [if (g.fy != 0) welt.dy],
                  andere: _andere,
                  fang: fang,
                )
              : Eingerastet.keins;
          welt += ein.versatz;
          auswahl.eingerastet = ein;
        }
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
    auswahl
      ..lasso = null
      ..eingerastet = Eingerastet.keins;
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
    auswahl
      ..lasso = null
      ..eingerastet = Eingerastet.keins;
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
