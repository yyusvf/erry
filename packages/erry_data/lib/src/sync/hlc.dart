import 'dart:math' as math;

/// Hybrid Logical Clock: Wanduhrzeit, Zähler und Gerät.
/// Bleibt richtig sortiert, auch wenn Geräte-Uhren falsch gehen.
class Hlc implements Comparable<Hlc> {
  const Hlc(this.millis, this.zaehler, this.geraet);

  /// Aus der Textform `000001700000000000-00000-geraet`.
  factory Hlc.parse(String s) {
    final t = s.split('-');
    return Hlc(int.parse(t[0]), int.parse(t[1]), t.sublist(2).join('-'));
  }

  static const Hlc null_ = Hlc(0, 0, '');

  final int millis;
  final int zaehler;
  final String geraet;

  @override
  int compareTo(Hlc other) {
    if (millis != other.millis) return millis.compareTo(other.millis);
    if (zaehler != other.zaehler) return zaehler.compareTo(other.zaehler);
    return geraet.compareTo(other.geraet);
  }

  bool operator >(Hlc other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) => other is Hlc && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(millis, zaehler, geraet);

  /// Textform, die sich auch als Text richtig sortiert.
  @override
  String toString() =>
      '${millis.toString().padLeft(15, '0')}-'
      '${zaehler.toString().padLeft(5, '0')}-$geraet';
}

/// Die Uhr eines Geräts.
class HlcUhr {
  HlcUhr(this.geraet, this.wanduhr, [this._letzte = Hlc.null_]);

  final String geraet;
  final int Function() wanduhr;
  Hlc _letzte;

  Hlc get letzte => _letzte;

  /// Zeitstempel für eine neue lokale Änderung.
  Hlc jetzt() {
    final w = wanduhr();
    _letzte = w > _letzte.millis
        ? Hlc(w, 0, geraet)
        : Hlc(_letzte.millis, _letzte.zaehler + 1, geraet);
    return _letzte;
  }

  /// Nach dem Einspielen einer fremden Änderung: Uhr nachziehen.
  void empfangen(Hlc fremd) {
    final w = wanduhr();
    final m = math.max(w, math.max(_letzte.millis, fremd.millis));
    final int z;
    if (m == _letzte.millis && m == fremd.millis) {
      z = math.max(_letzte.zaehler, fremd.zaehler) + 1;
    } else if (m == _letzte.millis) {
      z = _letzte.zaehler + 1;
    } else if (m == fremd.millis) {
      z = fremd.zaehler + 1;
    } else {
      z = 0;
    }
    _letzte = Hlc(m, z, geraet);
  }
}
