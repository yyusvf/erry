import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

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

  void leeren() => setzen(const {});

  set lasso(Rect? r) {
    if (r == _lasso) return;
    _lasso = r;
    notifyListeners();
  }

  /// Entfernt Kennungen, die es nicht mehr gibt (z. B. gelöscht).
  void bereinigen(bool Function(String) gibtEs) {
    if (_ids.every(gibtEs)) return;
    setzen(_ids.where(gibtEs));
  }
}
