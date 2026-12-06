import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Gemeinsamer Unterbau für Bilder und PDF-Seiten auf dem Board
/// (KONZEPT.md, 6): erzeugt Grafiken im Hintergrund, zuletzt Gewünschtes
/// zuerst, und hält alles unter einem festen Speicherbudget.
///
/// Schlüssel beginnen mit dem Dateinamen und einem `|`; was sich nicht
/// laden lässt, gilt für die ganze Datei eine Minute lang als kaputt.
abstract class GrafikSpeicher extends ChangeNotifier {
  GrafikSpeicher({required this.budget, this.gleichzeitig = 2});

  /// Höchstens so viele Bytes erzeugter Grafiken im Speicher.
  final int budget;

  /// So viele Grafiken werden gleichzeitig erzeugt.
  final int gleichzeitig;

  /// Erzeugt die Grafik zu [schluessel]; null, wenn die Datei fehlt oder
  /// unlesbar ist.
  @protected
  Future<ui.Image?> erzeugen(String schluessel);

  /// Erzeugte Grafiken; die Reihenfolge ist zugleich „zuletzt benutzt“.
  final _grafiken = <String, _Eintrag>{};

  /// Wartende Aufträge; zuletzt gewünschte zuerst (das ist, was man sieht).
  final _warten = <String>{};

  /// Gerade in Arbeit: nicht doppelt anstellen.
  final _inArbeit = <String>{};
  int _belegt = 0;
  int _bild = 0;
  bool _entsorgt = false;

  /// Dateien, die sich nicht laden ließen.
  final _kaputt = <String>{};
  final _wecker = <Timer>[];

  /// Belegter Speicher in Bytes (für Messungen).
  int get belegt => _belegt;

  /// Nichts wartet und nichts ist in Arbeit: alles Gewünschte ist da (für
  /// Messungen, etwa „PDF scharf nach dem Hineinzoomen“).
  bool get ruhig => _warten.isEmpty && _inArbeit.isEmpty;

  /// Wird vom Maler zu Beginn jedes Bildes gerufen: Was in diesem Bild
  /// gebraucht wird, verdrängt das Budget nicht.
  void neuesBild() => _bild++;

  static String dateiVon(String schluessel) =>
      schluessel.substring(0, schluessel.indexOf('|'));

  /// Ist [datei] gerade nicht zu laden (fehlt überall oder ist kaputt)?
  bool kaputt(String datei) => _kaputt.contains(datei);

  /// Die Grafik zu [schluessel], wenn schon erzeugt (zählt als benutzt).
  @protected
  ui.Image? vorhanden(String schluessel) {
    final e = _grafiken.remove(schluessel);
    if (e == null) return null;
    e.zuletzt = _bild;
    _grafiken[schluessel] = e;
    return e.bild;
  }

  /// [schluessel] erzeugen lassen, falls noch nicht da.
  @protected
  void anstellen(String schluessel) {
    if (_inArbeit.contains(schluessel) ||
        _grafiken.containsKey(schluessel) ||
        _kaputt.contains(dateiVon(schluessel))) {
      return;
    }
    _warten
      ..remove(schluessel)
      ..add(schluessel);
    // Was lange nicht mehr gewünscht wurde, ist aus dem Bild gescrollt.
    while (_warten.length > 64) {
      _warten.remove(_warten.first);
    }
    _weiter();
  }

  void _weiter() {
    while (_inArbeit.length < gleichzeitig &&
        _warten.isNotEmpty &&
        !_entsorgt) {
      final s = _warten.last;
      _warten.remove(s);
      _inArbeit.add(s);
      // Unabhängig von der Zone des Aufrufers (meist das Malen): Laden und
      // Erzeugen gehören keinem einzelnen Bild.
      Zone.root.run(
        () => _erzeugen(s).whenComplete(() {
          _inArbeit.remove(s);
          _weiter();
        }),
      );
    }
  }

  Future<void> _erzeugen(String schluessel) async {
    final datei = dateiVon(schluessel);
    if (_kaputt.contains(datei)) return;
    ui.Image? b;
    try {
      b = await erzeugen(schluessel);
    } on Object {
      b = null;
    }
    if (b == null) {
      _kaputt.add(datei);
      _wecker.add(
        Timer(const Duration(minutes: 1), () {
          // Nach einer Weile neu versuchen (z. B. wenn Drive wieder da ist).
          if (_entsorgt || !_kaputt.remove(datei)) return;
          notifyListeners();
        }),
      );
      return;
    }
    if (_entsorgt) {
      b.dispose();
      return;
    }
    _grafiken[schluessel] = _Eintrag(b, _bild);
    _belegt += b.width * b.height * 4;
    _verdraengen();
    notifyListeners();
  }

  void _verdraengen() {
    while (_belegt > budget) {
      final alt = _grafiken.entries
          .where((e) => e.value.zuletzt < _bild)
          .firstOrNull;
      if (alt == null) return; // alles wird gerade gebraucht
      _grafiken.remove(alt.key);
      _belegt -= alt.value.bild.width * alt.value.bild.height * 4;
      alt.value.bild.dispose();
    }
  }

  @override
  void dispose() {
    _entsorgt = true;
    for (final w in _wecker) {
      w.cancel();
    }
    for (final e in _grafiken.values) {
      e.bild.dispose();
    }
    _grafiken.clear();
    super.dispose();
  }
}

class _Eintrag {
  _Eintrag(this.bild, this.zuletzt);

  final ui.Image bild;
  int zuletzt;
}
