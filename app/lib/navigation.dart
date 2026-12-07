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

/// Reiter der rechten Leiste neben offenen Seiten (Feedback-Runde 1).
enum RechterReiter { aufgaben, termine, einstellungen }

/// Navigation mit „letztem Ort“ pro Projekt (nur auf diesem Gerät).
class Navigation extends ChangeNotifier {
  Navigation(this._dienste);

  final Dienste _dienste;
  Ziel _ziel = const ZielHeute();
  bool _seitenleiste = true;
  RechterReiter _reiter = RechterReiter.einstellungen;
  bool _rechtsOffen = true;
  bool _eingangSpalte = false;
  Set<String> _aufgeklappt = {};

  /// Projekte, deren Seiten in der Seitenleiste aufgeklappt sind (nur auf
  /// diesem Gerät, Feedback-Runde 1).
  bool aufgeklappt(String projektId) => _aufgeklappt.contains(projektId);

  void aufklappen(String projektId) {
    _aufgeklappt.contains(projektId)
        ? _aufgeklappt.remove(projektId)
        : _aufgeklappt.add(projektId);
    notifyListeners();
    _dienste.daten.lokalSchreiben(
      'aufgeklappt',
      _aufgeklappt.isEmpty ? null : _aufgeklappt.join(','),
    );
  }

  Ziel get ziel => _ziel;
  bool get seitenleiste => _seitenleiste;

  /// Offener Reiter der rechten Leiste, `null` = zu (nur auf diesem Gerät
  /// gemerkt). Auf Text-Seiten bleibt die Leiste beim Reiter Einstellungen
  /// zu, weil es dort nichts einzustellen gibt.
  RechterReiter? get rechts => _rechtsOffen ? _reiter : null;

  /// Knöpfe oben rechts: öffnet die Leiste mit diesem Reiter, wechselt den
  /// Reiter oder schließt sie, wenn er schon offen ist.
  void rechtsZeigen(RechterReiter r) {
    _rechtsOffen = !(_rechtsOffen && _reiter == r);
    _reiter = r;
    notifyListeners();
    _dienste.daten.lokalSchreiben('rechts', _rechtsOffen ? r.name : 'zu');
  }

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

  Future<void> laden() async {
    final d = _dienste.daten;
    _seitenleiste = await d.lokalLesen('seitenleiste') != 'zu';
    final rechts =
        await d.lokalLesen('rechts') ??
        // Vor Feedback-Runde 1 gab es nur das Einstellungs-Panel.
        (await d.lokalLesen('einstellungen') == 'zu' ? 'zu' : null);
    _rechtsOffen = rechts != 'zu';
    _reiter = RechterReiter.values.asNameMap()[rechts] ?? _reiter;
    _eingangSpalte = await d.lokalLesen('eingangSpalte') == 'auf';
    _aufgeklappt = {
      ...?(await d.lokalLesen('aufgeklappt'))
          ?.split(',')
          .where((x) => x.isNotEmpty),
    };
    final p = await d.lokalLesen('projekt');
    if (p != null) {
      _ziel = ZielProjekt(p, seiteId: await d.lokalLesen('ort.$p'));
    }
    notifyListeners();
  }

  /// Verlauf für Zurück und Vor (Feedback-Runde 1), nur in dieser Sitzung.
  final _zurueck = <Ziel>[];
  final _vor = <Ziel>[];
  static const _verlaufHoechstens = 50;

  bool get kannZurueck => _zurueck.isNotEmpty;
  bool get kannVor => _vor.isNotEmpty;

  void zurueck() {
    if (_zurueck.isEmpty) return;
    _vor.add(_ziel);
    _setzen(_zurueck.removeLast(), verlauf: false);
  }

  void vor() {
    if (_vor.isEmpty) return;
    _zurueck.add(_ziel);
    _setzen(_vor.removeLast(), verlauf: false);
  }

  static bool _gleich(Ziel a, Ziel b) => switch ((a, b)) {
    (ZielProjekt x, ZielProjekt y) =>
      x.projektId == y.projektId && x.seiteId == y.seiteId,
    _ => a.runtimeType == b.runtimeType,
  };

  void _setzen(Ziel z, {bool verlauf = true}) {
    if (verlauf && !_gleich(z, _ziel)) {
      _zurueck.add(_ziel);
      if (_zurueck.length > _verlaufHoechstens) _zurueck.removeAt(0);
      _vor.clear();
    }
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
