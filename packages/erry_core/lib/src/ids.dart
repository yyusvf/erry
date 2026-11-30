import 'dart:math';

final _zufall = Random.secure();

/// Neue, weltweit eindeutige ID (UUID Version 7).
///
/// Version 7 beginnt mit der Uhrzeit. Neue IDs sortieren sich deshalb grob
/// nach Entstehung, und Geräte können offline IDs erzeugen, ohne sich
/// abzusprechen.
String neueId([DateTime? zeit]) {
  final ms = (zeit ?? DateTime.now()).millisecondsSinceEpoch;
  final b = List<int>.generate(16, (_) => _zufall.nextInt(256));
  for (var i = 0; i < 6; i++) {
    b[i] = (ms >> (8 * (5 - i))) & 0xff;
  }
  b[6] = 0x70 | (b[6] & 0x0f); // Version 7
  b[8] = 0x80 | (b[8] & 0x3f); // Variante RFC 9562
  final hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
