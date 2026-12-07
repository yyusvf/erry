import 'dart:io';

import 'package:erry_board/erry_board.dart';
import 'package:erry_data/erry_data.dart';

import 'bilder_holen.dart';
import 'link_angaben.dart';

/// Holt Titel, Beschreibung und Vorschaubild für Links (PHASE-3.md,
/// Schritte 2 und 3) und legt das Bild als Datei ab, damit es mit
/// synchronisiert wird. Für Board und Eingang gemeinsam.
class LinkLader {
  LinkLader(this.daten);

  final ErryDaten daten;
  final _holer = LinkHoler();

  /// Was gerade geholt wird oder in dieser Sitzung schon offline war (pro
  /// Eintrag), damit nichts doppelt läuft.
  static final _laufend = <String>{};

  /// In Tests ohne Netz.
  static final ohneNetz = Platform.environment.containsKey('FLUTTER_TEST');

  /// Ob [id] jetzt geholt werden soll (merkt sich die Kennung).
  static bool anfangen(String id) => !ohneNetz && _laufend.add(id);

  /// Felder für [adresse]: Titel, Beschreibung, Stand (Namen mit
  /// [praefix], z. B. `s.` für Board-Elemente) und `datei` (Vorschaubild).
  /// Null, wenn die Seite nicht erreichbar war (beim nächsten Mal erneut).
  Future<Map<String, Object?>?> laden(
    String adresse, {
    required String praefix,
  }) async {
    final link = LinkAngaben.linkAus(adresse);
    final a = link == null ? const LinkAngaben() : await _holer.angaben(link);
    if (a == null) return null;
    String? datei;
    final bild = a.bild;
    if (bild != null) {
      final bytes = await _holer.bild(bild);
      final b = bytes == null
          ? null
          : await bildVorbereiten(
              RohDatei(bytes, 'vorschau.${bildEndung(bytes)}'),
            );
      if (b != null) datei = await daten.dateiAblegen(b.inhalt, b.endung);
    }
    String kurz(String s, int n) => s.length <= n ? s : '${s.substring(0, n)}…';
    return {
      '$praefix${ElementStil.titel}': kurz(a.titel, 300),
      '$praefix${ElementStil.beschreibung}': kurz(a.beschreibung, 600),
      '$praefix${ElementStil.linkStand}': 'fertig',
      'datei': ?datei,
    };
  }

  void schliessen() => _holer.schliessen();
}
