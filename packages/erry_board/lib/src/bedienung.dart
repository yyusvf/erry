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
import 'verbinder.dart';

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
    final ids = szene.mitKindern(auswahl.ids);
    _andere = [
      for (final e
          in bereich == null ? szene.elemente : szene.sichtbar(bereich))
        if (!ids.contains(e.id) && !e.istGruppe && szene.sichtbarIst(e.id))
          e.umriss,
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
    final roh = szene.amPunkt(welt, toleranz: 4 / kamera.zoom);
    if (roh != null) {
      // Klick außerhalb der betretenen Gruppe verlässt sie.
      final innen = auswahl.innen;
      if (innen != null && !szene.liegtIn(roh.id, innen)) auswahl.innen = null;
      final id = szene.waehlbar(roh.id, innen: auswahl.innen);
      if (umschalt) {
        auswahl.umschalten(id);
      } else if (!auswahl.enthaelt(id)) {
        auswahl.setzen({id});
      }
      _start = _ausgewaehlt();
      _modus = auswahl.enthaelt(id) && _start.isNotEmpty
          ? _Modus.verschieben
          : _Modus.keiner;
      if (_modus == _Modus.verschieben) _andereMerken();
      return;
    }
    if (!umschalt) auswahl.leeren();
    _vorLasso = auswahl.ids;
    _modus = _Modus.lasso;
  }

  /// Was sich bewegt: die Auswahl samt allem in ihren Gruppen. Gesperrtes
  /// (auch eine gesperrte Gruppe mit ihrem Inhalt) bleibt liegen.
  List<BoardElement> _ausgewaehlt() {
    final frei = [
      for (final id in auswahl.ids)
        if (szene.element(id) case final e? when !ElementStil.gesperrtVon(e))
          id,
    ];
    final ids = szene.mitKindern(frei);
    return [
      for (final e in szene.elemente)
        if (ids.contains(e.id) && !ElementStil.gesperrtVon(e))
          ?szene.gespeichert(e.id),
    ];
  }

  /// Der einzelne ausgewählte Rahmen, oder null.
  BoardElement? get _einzelnerRahmen {
    if (auswahl.ids.length != 1) return null;
    final e = _start.where((e) => e.id == auswahl.ids.single).firstOrNull;
    return e != null && e.istRahmen ? e : null;
  }

  /// Die einzelne ausgewählte Gruppe, die gerade bearbeitet wird.
  BoardElement? get _gruppe {
    if (auswahl.ids.length != 1) return null;
    final e = _start.where((e) => e.id == auswahl.ids.single).firstOrNull;
    return e != null && e.istGruppe ? e : null;
  }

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
          ..setzen({
            ..._vorLasso,
            for (final e in szene.innerhalb(r, innen: auswahl.innen)) e.id,
          });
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
        // Ein Rahmen ändert nur sich selbst, sein Inhalt bleibt, wie er ist.
        final rahmen = _einzelnerRahmen;
        if (rahmen != null) {
          szene.vorschau([
            _mit(
              rahmen,
              groesseAendern(rahmen, g, welt, proportional: umschalt),
            ),
          ]);
        } else if (_start.length == 1 &&
            _start.single.istLinie &&
            (g == Griff.linienStart || g == Griff.linienEnde)) {
          // Linienende: dockt an einem Element an (PHASE-4.md, 7).
          final e = _start.single;
          final anfang = g == Griff.linienStart;
          final dock = Verbinder.andocken(szene, e, welt, anfang: anfang);
          final ziel = szene.element(
            dock['s.${anfang ? ElementStil.von : ElementStil.bis}']
                    as String? ??
                '',
          );
          auswahl.andockZiel = ziel?.umriss;
          szene.vorschau([
            _mit(e, {...groesseAendern(e, g, welt), ...dock}),
          ]);
        } else if (_start.length == 1 && !_start.single.istGruppe) {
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
          final teile = [
            for (final e in _start)
              if (!e.istGruppe) e,
          ];
          final neu = gruppeSkalieren(teile, g, welt, proportional: umschalt);
          szene.vorschau([for (final e in teile) _mit(e, neu[e.id]!)]);
        }
      case _Modus.drehen:
        final gruppe = _gruppe;
        if (gruppe != null) {
          final w = neueDrehung(gruppe, _startWelt, welt, einrasten: umschalt);
          szene.vorschau([
            for (final e in _start)
              if (!e.istGruppe) _mit(e, umPunktDrehen(e, gruppe.mitte, w)),
          ]);
          return;
        }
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
      ..andockZiel = null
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
    final zuordnung = modus == _Modus.verschieben
        ? _rahmenZuordnung()
        : const <String, String?>{};
    const verbindung = [
      's.${ElementStil.von}',
      's.${ElementStil.vonAnker}',
      's.${ElementStil.bis}',
      's.${ElementStil.bisAnker}',
    ];
    final op = BoardOperation.aendern(name, _start, (e) {
      final neu = szene.element(e.id)!.felder;
      return {
        for (final k in ['x', 'y', 'breite', 'hoehe', 'drehung'])
          if (neu[k] != e.felder[k]) k: neu[k],
        if (e.istLinie)
          for (final k in verbindung)
            if (neu[k] != e.felder[k]) k: neu[k],
        if (zuordnung.containsKey(e.id)) 'eltern': zuordnung[e.id],
      };
    });
    if (op.leer) {
      szene.vorschauEnde();
      return null;
    }
    szene.vorschauBisZumNaechstenStand();
    return op;
  }

  /// Nach dem Verschieben: Was mit seiner Mitte in einem Rahmen landet,
  /// gehört zu ihm; was herausgezogen wurde, nicht mehr (PHASE-4.md, 3).
  /// Nur für Ausgewähltes, das frei oder direkt in einem Rahmen liegt.
  Map<String, String?> _rahmenZuordnung() {
    final bewegt = szene.mitKindern(auswahl.ids);
    final neu = <String, String?>{};
    for (final id in auswahl.ids) {
      final e = szene.element(id);
      if (e == null || e.istRahmen || !_start.any((s) => s.id == id)) {
        continue;
      }
      final alt = e.eltern;
      if (alt != null && !(szene.element(alt)?.istRahmen ?? false)) continue;
      final ziel = szene.rahmenAm(e.umriss.center, ohne: bewegt)?.id;
      if (ziel != alt) neu[id] = ziel;
    }
    return neu;
  }

  void abbrechen() {
    _modus = _Modus.keiner;
    auswahl
      ..andockZiel = null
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
