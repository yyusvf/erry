/// Reihenfolge als „fraktionaler Index“ (KONZEPT.md, Abschnitt 5).
///
/// Jedes Element bekommt einen Text-Schlüssel. Sortiert wird einfach nach
/// diesem Text. Um ein Element zwischen zwei andere zu schieben, bekommt es
/// einen neuen Schlüssel, der dazwischen liegt – die anderen bleiben
/// unverändert. Das vermeidet Sync-Konflikte beim Umsortieren.
///
/// Verfahren nach „fractional-indexing“ (D. Greenspan), Ziffern Base 62.
library;

const String _ziffern =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// Schlüssel zwischen [vor] und [nach]. `null` heißt: Anfang bzw. Ende.
String zwischen(String? vor, String? nach) {
  final a = vor ?? '';
  if (nach != null && a.compareTo(nach) >= 0) {
    throw ArgumentError('„$vor“ muss vor „$nach“ liegen');
  }
  if (a.endsWith('0') || (nach?.endsWith('0') ?? false)) {
    throw ArgumentError('Schlüssel dürfen nicht auf 0 enden');
  }
  return _mitte(a, nach);
}

/// Schlüssel für [anzahl] Elemente am Ende einer Liste, gleichmäßig verteilt.
List<String> amEnde(String? letzter, int anzahl) {
  final ergebnis = <String>[];
  var v = letzter;
  for (var i = 0; i < anzahl; i++) {
    v = zwischen(v, null);
    ergebnis.add(v);
  }
  return ergebnis;
}

String _mitte(String a, String? b) {
  if (b != null) {
    var n = 0;
    while ((n < a.length ? a[n] : '0') == b[n]) {
      n++;
    }
    if (n > 0) {
      return b.substring(0, n) +
          _mitte(n < a.length ? a.substring(n) : '', b.substring(n));
    }
  }
  final ziffA = a.isEmpty ? 0 : _ziffern.indexOf(a[0]);
  final ziffB = b == null ? _ziffern.length : _ziffern.indexOf(b[0]);
  if (ziffB - ziffA > 1) {
    return _ziffern[((ziffA + ziffB) / 2).round()];
  }
  if (b != null && b.length > 1) return b.substring(0, 1);
  return _ziffern[ziffA] + _mitte(a.isEmpty ? '' : a.substring(1), null);
}

/// Wie [zwischen], aber nie ein Fehler: Haben die Nachbarn nach einem
/// Sync denselben Schlüssel, landet der Eintrag direkt hinter [vor].
String zwischenSicher(String? vor, String? nach) {
  try {
    return zwischen(vor, nach);
  } on ArgumentError {
    return zwischen(vor, null);
  }
}
