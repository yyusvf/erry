import 'dart:async';

import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Wie es um den Zugriff auf den Apple Kalender steht.
enum KalenderZugriff {
  /// Noch nicht geprüft.
  unbekannt,

  /// Noch nicht gefragt: Erry kann um Erlaubnis bitten.
  offen,

  /// Erlaubt: Termine werden gelesen und gespiegelt.
  voll,

  /// In den Systemeinstellungen verweigert.
  verweigert,

  /// Auf diesem Gerät gibt es keinen Apple Kalender (Windows) –
  /// Termine kommen dann über den Sync vom Mac oder iPhone.
  keiner,
}

/// Liest Termine über das Swift-Modul (Kanal „erry/kalender“) und spiegelt
/// sie in den Sync (KONZEPT.md, 8). Die Oberfläche liest Termine immer aus
/// der Datenbank – auf Mac, iPhone und Windows gleich.
class KalenderDienst {
  KalenderDienst(this._daten, {this.aktiv = true}) {
    if (aktiv) _kanal.setMethodCallHandler(_vomKalender);
  }

  final ErryDaten _daten;

  /// Aus in der Prüffassung und in Tests: dort nie den echten Kalender lesen.
  final bool aktiv;

  static const _kanal = MethodChannel('erry/kalender');

  /// So weit voraus wird gespiegelt (für Windows und die Übersicht).
  static const zeitraum = Duration(days: 56);

  final zugriff = ValueNotifier(KalenderZugriff.unbekannt);
  Timer? _takt;
  Timer? _verzoegert;
  bool _laeuft = false;

  Future<void> starten() async {
    if (!aktiv) {
      zugriff.value = KalenderZugriff.keiner;
      return;
    }
    await _statusPruefen();
    if (zugriff.value == KalenderZugriff.voll) {
      unawaited(abgleichen());
    }
    // Auch ohne Änderung regelmäßig, damit der Zeitraum mitwandert.
    _takt = Timer.periodic(const Duration(minutes: 10), (_) => abgleichen());
  }

  void beenden() {
    _takt?.cancel();
    _verzoegert?.cancel();
  }

  Future<void> _statusPruefen() async {
    try {
      final s = await _kanal.invokeMethod<String>('status');
      zugriff.value = switch (s) {
        'voll' => KalenderZugriff.voll,
        'offen' => KalenderZugriff.offen,
        _ => KalenderZugriff.verweigert,
      };
    } on MissingPluginException {
      zugriff.value = KalenderZugriff.keiner;
    }
  }

  /// Fragt einmal nach der Erlaubnis (Systemdialog).
  Future<void> erlauben() async {
    if (zugriff.value != KalenderZugriff.offen) return;
    final ok = await _kanal.invokeMethod<bool>('zugriff') ?? false;
    zugriff.value = ok ? KalenderZugriff.voll : KalenderZugriff.verweigert;
    if (ok) await abgleichen();
  }

  Future<dynamic> _vomKalender(MethodCall aufruf) async {
    if (aufruf.method == 'geaendert') {
      // Der Kalender meldet oft mehrere Änderungen hintereinander.
      _verzoegert?.cancel();
      _verzoegert = Timer(const Duration(seconds: 1), abgleichen);
    }
  }

  /// Liest den Zeitraum ab heute und spiegelt ihn. Ohne Zugriff passiert
  /// nichts.
  Future<void> abgleichen() async {
    if (!aktiv || _laeuft || zugriff.value != KalenderZugriff.voll) return;
    _laeuft = true;
    try {
      final jetzt = DateTime.now();
      final von = DateTime(jetzt.year, jetzt.month, jetzt.day);
      final bis = von.add(zeitraum);
      final roh = await _kanal.invokeListMethod<Map<Object?, Object?>>(
        'termine',
        {'von': von.millisecondsSinceEpoch, 'bis': bis.millisecondsSinceEpoch},
      );
      await _daten.termineSpiegeln(
        [for (final m in roh ?? const <Map<Object?, Object?>>[]) ausKanal(m)],
        von: von,
        bis: bis,
      );
    } on PlatformException {
      // Zugriff inzwischen entzogen: beim nächsten Start neu prüfen.
      await _statusPruefen();
    } finally {
      _laeuft = false;
    }
  }

  @visibleForTesting
  static Termin ausKanal(Map<Object?, Object?> m) => Termin(
    id: m['id']! as String,
    titel: m['titel'] as String? ?? '',
    start: DateTime.fromMillisecondsSinceEpoch(m['start']! as int),
    ende: DateTime.fromMillisecondsSinceEpoch(m['ende']! as int),
    ganztaegig: m['ganztaegig'] as bool? ?? false,
    ort: m['ort'] as String? ?? '',
    kalender: m['kalender'] as String? ?? '',
    farbe: m['farbe'] as String? ?? '',
  );
}
