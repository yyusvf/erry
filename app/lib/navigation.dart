import 'package:flutter/foundation.dart';

import 'dienste.dart';

/// Wohin die App gerade zeigt (KONZEPT.md, 4).
sealed class Ziel {
  const Ziel();
}

class ZielHeute extends Ziel {
  const ZielHeute();
}

/// Der Eingang (PHASE-3.md, Schritt 3).
class ZielEingang extends Ziel {
  const ZielEingang();
}

class ZielPapierkorb extends Ziel {
  const ZielPapierkorb();
}

/// Liste aller Projekte (nur auf dem iPhone; am Mac zeigt die Seitenleiste
/// sie ständig).
class ZielProjekte extends Ziel {
  const ZielProjekte();
}

/// Ein Projekt: Übersicht ([seiteId] == null) oder eine Seite.
class ZielProjekt extends Ziel {
  const ZielProjekt(this.projektId, {this.seiteId});

  final String projektId;
  final String? seiteId;
}

/// Navigation mit „letztem Ort“ pro Projekt (nur auf diesem Gerät).
class Navigation extends ChangeNotifier {
  Navigation(this._dienste);

  final Dienste _dienste;
  Ziel _ziel = const ZielHeute();
  bool _seitenleiste = true;
  bool _einstellungen = true;
  bool _eingangSpalte = false;

  Ziel get ziel => _ziel;
  bool get seitenleiste => _seitenleiste;

  /// Einstellungs-Panel rechts neben Boards (nur auf diesem Gerät gemerkt).
  bool get einstellungen => _einstellungen;

  /// Eingang als Spalte neben offenen Seiten (nur auf diesem Gerät).
  bool get eingangSpalte => _eingangSpalte;

  void eingangSpalteUmschalten() {
    _eingangSpalte = !_eingangSpalte;
    notifyListeners();
    _dienste.daten.lokalSchreiben(
      'eingangSpalte',
      _eingangSpalte ? 'auf' : null,
    );
  }

  void einstellungenUmschalten() {
    _einstellungen = !_einstellungen;
    notifyListeners();
    _dienste.daten.lokalSchreiben(
      'einstellungen',
      _einstellungen ? null : 'zu',
    );
  }

  Future<void> laden() async {
    final d = _dienste.daten;
    _seitenleiste = await d.lokalLesen('seitenleiste') != 'zu';
    _einstellungen = await d.lokalLesen('einstellungen') != 'zu';
    _eingangSpalte = await d.lokalLesen('eingangSpalte') == 'auf';
    final p = await d.lokalLesen('projekt');
    if (p != null) {
      _ziel = ZielProjekt(p, seiteId: await d.lokalLesen('ort.$p'));
    }
    notifyListeners();
  }

  void _setzen(Ziel z) {
    _ziel = z;
    notifyListeners();
    final d = _dienste.daten;
    if (z is ZielProjekt) {
      d
        ..lokalSchreiben('projekt', z.projektId)
        ..lokalSchreiben('ort.${z.projektId}', z.seiteId);
    } else {
      d.lokalSchreiben('projekt', null);
    }
  }

  void heute() => _setzen(const ZielHeute());
  void eingang() => _setzen(const ZielEingang());

  /// Öffnet die Schnellsuche (⌘K) über dem aktuellen Ort; man bleibt, wo
  /// man ist, bis man einen Treffer wählt.
  final sucheAngefragt = ValueNotifier(0);
  void suche() => sucheAngefragt.value++;
  void papierkorb() => _setzen(const ZielPapierkorb());
  void projekte() => _setzen(const ZielProjekte());

  /// Öffnet ein Projekt dort, wo du zuletzt warst (KONZEPT.md, 4).
  Future<void> projektOeffnen(String id) async {
    final ort = await _dienste.daten.lokalLesen('ort.$id');
    _setzen(ZielProjekt(id, seiteId: ort));
  }

  void uebersicht(String projektId) => _setzen(ZielProjekt(projektId));

  void seiteOeffnen(String projektId, String seiteId) =>
      _setzen(ZielProjekt(projektId, seiteId: seiteId));

  /// Zurück zur Übersicht des aktuellen Projekts (⌘↑ bzw. Alt+↑).
  void nachOben() {
    final z = _ziel;
    if (z is ZielProjekt && z.seiteId != null) uebersicht(z.projektId);
  }

  void seitenleisteUmschalten() {
    _seitenleiste = !_seitenleiste;
    notifyListeners();
    _dienste.daten.lokalSchreiben('seitenleiste', _seitenleiste ? 'auf' : 'zu');
  }
}
