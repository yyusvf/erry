import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:erry_data/erry_data.dart';
import 'package:erry_drive/erry_drive.dart';
import 'package:flutter/foundation.dart';

import 'aktualisierung.dart';
import 'beispiel.dart';
import 'kalender/kalender_dienst.dart';
import 'sicherung.dart';

/// Wie es um den Sync steht – für die Anzeige unten in der Seitenleiste.
enum SyncPhase { nichtVerbunden, aktuell, gleichtAb, offline, fehler }

@immutable
class SyncZustand {
  const SyncZustand(this.phase, {this.meldung, this.zuletzt, this.wartend = 0});

  final SyncPhase phase;
  final String? meldung;
  final DateTime? zuletzt;

  /// Änderungen, die noch nicht hochgeladen sind.
  final int wartend;
}

/// Alles, was die App im Hintergrund braucht: Daten, Anmeldung, Sync.
class Dienste {
  Dienste._(
    this.daten,
    this.zugang, {
    bool kalender = true,
    this.beispiel = false,
  }) : kalender = KalenderDienst(daten, aktiv: kalender);

  /// Beispiel-Modus: eigene Datenbank mit Beispieldaten, kein Sync, kein
  /// Kalender. Deine echten Daten bleiben unberührt.
  final bool beispiel;

  /// Schaltet den Beispiel-Modus um (gesetzt von der App-Wurzel; in der
  /// Prüffassung und in Tests nicht verfügbar).
  VoidCallback? beispielUmschalten;

  final ErryDaten daten;
  final GoogleZugang? zugang;

  /// Apple Kalender (Mac, iPhone); auf Windows nur gespiegelt.
  final KalenderDienst kalender;

  /// Updates mit einem Klick (Windows, nur Builds von GitHub).
  late final aktualisierung = Aktualisierung(
    installieren: (installer) async {
      await Aktualisierung.installerStarten(installer);
      // Sauber schließen; der Installer startet Erry danach neu.
      await beenden();
      exit(0);
    },
  );

  /// Tägliche Sicherung; nur mit deiner echten Datenbank.
  Sicherung? sicherung;
  final zustand = ValueNotifier(const SyncZustand(SyncPhase.nichtVerbunden));

  DriveAblage? _ablage;
  Timer? _takt;
  bool _gestartet = false;
  bool _laeuft = false;
  int _runden = 0;

  /// Abgleich alle 15 Sekunden (KONZEPT.md, 9).
  static const takt = Duration(seconds: 15);

  /// [datenbank]: Name der Datenbankdatei. [google]: mit Anmeldung/Sync.
  static Future<Dienste> starten({
    String datenbank = 'erry',
    bool google = true,
  }) async {
    final beispiel = datenbank == beispielDatenbank;
    final db = ErryDatenbank(_oeffnen(datenbank));
    if (datenbank != 'erry') {
      // Prüffassung: jedes Mal mit leerer Datenbank beginnen.
      for (final t in db.allTables) {
        await db.customStatement('DELETE FROM ${t.actualTableName}');
      }
    }
    final daten = await ErryDaten.oeffnen(
      db,
      namensVorschlag: Platform.operatingSystem,
      dateiOrdner: await dateiOrdner(),
    );
    const projekt = GoogleProjekt.ausUmgebung();
    final zugang = google && !beispiel && projekt.vollstaendig
        ? GoogleZugang(projekt)
        : null;
    if (beispiel) await beispielDatenAnlegen(daten, DateTime.now());
    // Prüffassung und Beispiel-Modus lesen nie deinen echten Kalender.
    final d = Dienste._(
      daten,
      zugang,
      kalender: datenbank == 'erry',
      beispiel: beispiel,
    );
    unawaited(d.kalender.starten());
    if (datenbank == 'erry') {
      d.aktualisierung.starten();
      d.sicherung = Sicherung(daten);
      unawaited(d.sicherung!.beiBedarf());
    }
    try {
      if (await zugang?.wiederherstellen() ?? false) d._verbunden();
    } catch (_) {
      // Ohne Anmeldung starten; der Nutzer kann sich neu verbinden.
    }
    return d;
  }

  /// Liest bzw. schreibt einen Merker dieses Geräts in der echten
  /// Datenbank, ohne Sync und Kalender zu starten.
  static Future<String?> merkerLesen(String schluessel) =>
      _mitEchterDatenbank((d) => d.lokalLesen(schluessel));

  static Future<void> merkerSchreiben(String schluessel, String? wert) =>
      _mitEchterDatenbank((d) => d.lokalSchreiben(schluessel, wert));

  static Future<T> _mitEchterDatenbank<T>(
    Future<T> Function(ErryDaten) f,
  ) async {
    final db = ErryDatenbank(_oeffnen('erry'));
    try {
      return await f(
        await ErryDaten.oeffnen(db, namensVorschlag: Platform.operatingSystem),
      );
    } finally {
      await db.close();
    }
  }

  /// Datenbankdatei: auf Mac und iPhone im Dokumente-Ordner des App-
  /// Containers (wie bisher), auf Windows im App-Datenordner statt in
  /// „Dokumente“, damit dort keine Erry-Datei herumliegt.
  static QueryExecutor _oeffnen(String name) => driftDatabase(
    name: name,
    native: Platform.isWindows
        ? const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          )
        : null,
  );

  /// Ordner für Bilder und andere Dateien auf diesem Gerät (alle
  /// Datenbanken teilen ihn; Dateien sind nach Inhalt benannt).
  static Future<Directory> dateiOrdner() async =>
      Directory('${(await getApplicationSupportDirectory()).path}/dateien');

  /// Name der Datenbank im Beispiel-Modus.
  static const beispielDatenbank = 'erry_beispiel';

  /// Hält Sync und Kalender an und schließt die Datenbank (beim Wechsel in
  /// den oder aus dem Beispiel-Modus).
  Future<void> beenden() async {
    _takt?.cancel();
    kalender.beenden();
    // Kurz warten, bis die Oberfläche ihre Abfragen beendet hat.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await daten.db.close();
  }

  /// Für Messfassungen (Stresstest): ohne Google, Sync und Kalender, mit
  /// eigener Datenbank.
  static Dienste messung(ErryDaten daten) =>
      Dienste._(daten, null, kalender: false);

  /// Für Tests: ohne Google, mit fertiger Datenbank.
  @visibleForTesting
  static Dienste ohneGoogle(ErryDaten daten) =>
      Dienste._(daten, null, kalender: false);

  bool get angemeldet => zugang?.angemeldet ?? false;

  /// Lesen im eigenen Drive (Drive-Browser, PHASE-3.md, Schritt 5); null
  /// ohne Google-Anmeldung.
  DriveBrowser? get driveBrowser {
    final api = zugang?.driveApi;
    final client = zugang?.client;
    return api == null || client == null ? null : DriveBrowser(api, client);
  }

  Future<void> anmelden() async {
    final z = zugang;
    if (z == null) return;
    try {
      await z.anmelden();
      _verbunden();
    } on DriveFehler catch (e) {
      zustand.value = SyncZustand(SyncPhase.fehler, meldung: e.meldung);
    }
  }

  Future<void> abmelden() async {
    _takt?.cancel();
    _ablage = null;
    _gestartet = false;
    daten.dateien.fern = null;
    await zugang?.abmelden();
    zustand.value = const SyncZustand(SyncPhase.nichtVerbunden);
  }

  void _verbunden() {
    _ablage = DriveAblage(zugang!.driveApi!);
    daten.dateien
      ..fern = _ablage
      ..fernVergessen();
    _takt?.cancel();
    _takt = Timer.periodic(takt, (_) => abgleichen());
    unawaited(abgleichen());
  }

  /// Einmal abgleichen. Fehler landen in [zustand], nie als Absturz.
  Future<void> abgleichen() async {
    final ablage = _ablage;
    if (ablage == null || _laeuft) return;
    _laeuft = true;
    final vorher = zustand.value;
    zustand.value = SyncZustand(
      SyncPhase.gleichtAb,
      zuletzt: vorher.zuletzt,
      wartend: vorher.wartend,
    );
    try {
      if (!_gestartet) {
        await daten.sync.starten(ablage);
        _gestartet = true;
      } else {
        await daten.sync.abgleichen(ablage);
      }
      // Bilder und andere Dateien: eigene hochladen; auf Mac und Windows
      // fehlende vorab holen, das iPhone holt nur, was es gerade zeigt.
      await daten.dateien.hochladen();
      if (!Platform.isIOS) {
        await daten.dateien.vorabHolen(await daten.benutzteDateien());
      }
      // Etwa alle 10 Minuten: Gesamtstand schreiben und aufräumen.
      if (++_runden % 40 == 0) {
        await daten.sync.standSchreiben(ablage);
        await daten.sync.aufraeumen(ablage);
      }
      zustand.value = SyncZustand(
        SyncPhase.aktuell,
        zuletzt: DateTime.now(),
        wartend: await daten.sync.wartend(),
      );
      unawaited(sicherung?.beiBedarf(ablage: ablage));
    } on AnmeldungAbgelaufen catch (e) {
      _takt?.cancel();
      _ablage = null;
      zustand.value = SyncZustand(SyncPhase.fehler, meldung: e.meldung);
    } on AblageNichtErreichbar {
      zustand.value = SyncZustand(
        SyncPhase.offline,
        meldung: const DriveOffline().meldung,
        zuletzt: vorher.zuletzt,
        wartend: await daten.sync.wartend(),
      );
    } on DriveFehler catch (e) {
      zustand.value = SyncZustand(
        SyncPhase.fehler,
        meldung: e.meldung,
        zuletzt: vorher.zuletzt,
        wartend: await daten.sync.wartend(),
      );
    } finally {
      _laeuft = false;
    }
  }
}
