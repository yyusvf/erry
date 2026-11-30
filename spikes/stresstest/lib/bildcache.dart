import 'dart:collection';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import 'daten.dart';

/// Bild-Cache mit Detailstufen und festem Speicherbudget (KONZEPT.md, 6).
///
/// - lädt nur, was gerade gebraucht wird, höchstens [parallel] gleichzeitig
/// - neueste Anfragen zuerst (der aktuelle Ausschnitt hat Vorrang)
/// - wirft zuerst die am längsten ungenutzten Bilder raus, aber nie solche,
///   die im aktuellen Bild sichtbar sind
class BildCache extends ChangeNotifier {
  BildCache(this.daten, {required this.budgetBytes, this.parallel = 4});

  final Testdaten daten;
  final int budgetBytes;
  final int parallel;

  final LinkedHashMap<String, ui.Image> _bilder = LinkedHashMap();
  final List<String> _warteschlange = [];
  final Set<String> _laeuft = {};
  int _bytes = 0;
  int _bild = 0;
  final Map<String, int> _zuletztGenutzt = {};
  PdfDocument? _pdf;

  /// Für die Messung: wie viele Anfragen noch offen sind.
  int get offen => _warteschlange.length + _laeuft.length;
  int get bytes => _bytes;
  int get anzahl => _bilder.length;

  Future<void> pdfOeffnen() async {
    await pdfrxFlutterInitialize();
    _pdf = await PdfDocument.openFile(daten.pdf);
  }

  /// Beginnt ein neues Bild (für „nie Sichtbares rauswerfen“).
  void neuesBild() => _bild++;

  /// Liefert das beste schon geladene Bild für [schluessel] und stößt das
  /// Laden der gewünschten Stufe an.
  ui.Image? holen(String schluessel, List<String> ersatz) {
    final b = _bilder[schluessel];
    if (b != null) {
      _zuletztGenutzt[schluessel] = _bild;
      _bilder.remove(schluessel);
      _bilder[schluessel] = b; // ans Ende = zuletzt benutzt
      return b;
    }
    if (!_laeuft.contains(schluessel)) {
      _warteschlange.remove(schluessel);
      _warteschlange.add(schluessel);
      _pumpen();
    }
    for (final e in ersatz) {
      final x = _bilder[e];
      if (x != null) {
        _zuletztGenutzt[e] = _bild;
        return x;
      }
    }
    return null;
  }

  void _pumpen() {
    while (_laeuft.length < parallel && _warteschlange.isNotEmpty) {
      final s = _warteschlange.removeLast();
      _laeuft.add(s);
      _laden(s).then((bild) {
        _laeuft.remove(s);
        if (bild != null) {
          _bilder[s] = bild;
          _bytes += bild.width * bild.height * 4;
          _zuletztGenutzt[s] = _bild;
          _aufraeumen();
          notifyListeners();
        }
        _pumpen();
      });
    }
    // Alte Anfragen, die keiner mehr braucht, verwerfen.
    if (_warteschlange.length > 200) {
      _warteschlange.removeRange(0, _warteschlange.length - 200);
    }
  }

  Future<ui.Image?> _laden(String s) async {
    try {
      final teile = s.split(':');
      final stufe = int.parse(teile[2]);
      if (teile[0] == 'foto') {
        final bytes = await File(daten.foto(int.parse(teile[1]), stufe))
            .readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        return (await codec.getNextFrame()).image;
      }
      final seite = _pdf?.pages[int.parse(teile[1])];
      if (seite == null) return null;
      return await seite.renderForDisplay(
        fullWidth: stufe.toDouble(),
        fullHeight: stufe * seite.height / seite.width,
        backgroundColor: 0xFFFFFFFF,
      );
    } catch (_) {
      return null;
    }
  }

  void _aufraeumen() {
    if (_bytes <= budgetBytes) return;
    final schluessel = _bilder.keys.toList();
    for (final s in schluessel) {
      if (_bytes <= budgetBytes * 0.9) break;
      if (_zuletztGenutzt[s] == _bild) continue; // gerade sichtbar
      final b = _bilder.remove(s)!;
      _bytes -= b.width * b.height * 4;
      b.dispose();
    }
  }

  /// Alles verwerfen (für einen sauberen Messstart).
  void leeren() {
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
    _warteschlange.clear();
    _bytes = 0;
    notifyListeners();
  }
}
