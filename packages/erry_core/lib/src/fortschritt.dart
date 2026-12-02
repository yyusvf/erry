import 'modelle.dart';

/// Fortschritt als Anteil erledigt, z. B. 4 von 9 (KONZEPT.md, 5).
class Fortschritt {
  const Fortschritt(this.erledigt, this.gesamt);

  final int erledigt;
  final int gesamt;

  double get anteil => gesamt == 0 ? 0 : erledigt / gesamt;

  @override
  String toString() => '$erledigt/$gesamt';

  @override
  bool operator ==(Object other) =>
      other is Fortschritt &&
      other.erledigt == erledigt &&
      other.gesamt == gesamt;

  @override
  int get hashCode => Object.hash(erledigt, gesamt);
}

/// Rechnet Fortschritte über den Aufgabenbaum eines Projekts.
/// Aufgaben im Papierkorb zählen nicht mit.
class AufgabenBaum {
  AufgabenBaum(Iterable<Aufgabe> aufgaben) {
    for (final a in aufgaben) {
      if (a.imPapierkorb) continue;
      _alle[a.id] = a;
      _kinder.putIfAbsent(a.elternId, () => []).add(a);
    }
    for (final liste in _kinder.values) {
      // Bei gleichem Schlüssel (offline auf zwei Geräten angelegt) nach id,
      // damit alle Geräte gleich sortieren.
      liste.sort(
        (x, y) => x.reihenfolge != y.reihenfolge
            ? x.reihenfolge.compareTo(y.reihenfolge)
            : x.id.compareTo(y.id),
      );
    }
  }

  final Map<String, Aufgabe> _alle = {};
  final Map<String?, List<Aufgabe>> _kinder = {};

  /// Direkte Kinder; `null` = Aufgaben direkt im Projekt.
  List<Aufgabe> kinder(String? elternId) => _kinder[elternId] ?? const [];

  /// Fortschritt einer Aufgabe: Anteil erledigter direkter Unteraufgaben.
  /// Ohne Unteraufgaben: 1/1 oder 0/1.
  Fortschritt aufgabe(String id) {
    final k = kinder(id);
    if (k.isEmpty) return Fortschritt(_alle[id]?.erledigt ?? false ? 1 : 0, 1);
    return Fortschritt(k.where((a) => a.erledigt).length, k.length);
  }

  /// Fortschritt des Projekts: Anteil erledigter Aufgaben direkt im Projekt.
  Fortschritt get projekt {
    final k = kinder(null);
    return Fortschritt(k.where((a) => a.erledigt).length, k.length);
  }
}
