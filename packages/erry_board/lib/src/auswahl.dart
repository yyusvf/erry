import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'einrasten.dart';

/// Was auf dem Board ausgewählt ist (PHASE-2.md, Schritt 4). Wird später
/// auch vom Einstellungs-Panel gelesen.
class Auswahl extends ChangeNotifier {
  Set<String> _ids = const {};

  /// Lasso während des Aufziehens (Board-Koordinaten).
  Rect? _lasso;

  Set<String> get ids => _ids;
  Rect? get lasso => _lasso;
  bool get leer => _ids.isEmpty;
  bool enthaelt(String id) => _ids.contains(id);

  void setzen(Iterable<String> ids) {
    final neu = Set<String>.unmodifiable(ids);
    if (setEquals(neu, _ids)) return;
    _ids = neu;
    notifyListeners();
  }

  void umschalten(String id) =>
      setzen(_ids.contains(id) ? (_ids.toSet()..remove(id)) : {..._ids, id});

  void leeren() {
    innen = null;
    setzen(const {});
  }

  /// Betretene Gruppe (Doppelklick): Klicks wählen dann ihre Elemente
  /// einzeln (PHASE-4.md, Schritt 2).
  String? innen;

  set lasso(Rect? r) {
    if (r == _lasso) return;
    _lasso = r;
    notifyListeners();
  }

  /// Element, an dem ein gezogenes Linienende andocken würde
  /// (PHASE-4.md, 7; nur während des Ziehens).
  Rect? _andockZiel;
  Rect? get andockZiel => _andockZiel;
  set andockZiel(Rect? r) {
    if (r == _andockZiel) return;
    _andockZiel = r;
    notifyListeners();
  }

  /// Hilfslinien und Abstandsmaße beim Einrasten (nur während des Ziehens).
  Eingerastet _eingerastet = Eingerastet.keins;
  Eingerastet get eingerastet => _eingerastet;
  set eingerastet(Eingerastet e) {
    if (identical(e, _eingerastet)) return;
    if (e.linien.isEmpty &&
        e.masse.isEmpty &&
        _eingerastet.linien.isEmpty &&
        _eingerastet.masse.isEmpty) {
      return;
    }
    _eingerastet = e;
    notifyListeners();
  }

  /// Entfernt Kennungen, die es nicht mehr gibt (z. B. gelöscht).
  void bereinigen(bool Function(String) gibtEs) {
    if (_ids.every(gibtEs)) return;
    setzen(_ids.where(gibtEs));
  }
}
