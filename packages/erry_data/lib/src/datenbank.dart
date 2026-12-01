import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import 'datenbank.steps.dart';
import 'sync/aenderung.dart';
import 'sync/hlc.dart';
import 'sync/zeilen.dart';
import 'tabellen.dart';

part 'datenbank.g.dart';

/// Die lokale Datenbank auf jedem Gerät (KONZEPT.md, Abschnitt 9).
///
/// Wird mit einem [QueryExecutor] geöffnet: in der App über drift_flutter,
/// in Tests im Speicher. Jede Schema-Änderung erhöht [schemaVersion] und
/// bekommt einen geprüften Migrationsschritt (siehe test/drift).
@DriftDatabase(
  tables: [
    Bereiche,
    Projekte,
    Seiten,
    Aufgaben,
    KalenderRegeln,
    Termine,
    Felder,
    Ausgang,
    SyncWerte,
    Fassungen,
  ],
)
class ErryDatenbank extends _$ErryDatenbank {
  ErryDatenbank(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        // Sync kommt dazu: neue Tabellen anlegen und alles, was bisher nur
        // lokal existierte, in den Feldspeicher und den Ausgang übernehmen –
        // so wird es beim ersten Abgleich hochgeladen.
        await m.createTable(schema.felder);
        await m.createIndex(schema.felderEintrag);
        await m.createTable(schema.ausgang);
        await m.createTable(schema.syncWerte);
        await m.createTable(schema.fassungen);
        var zaehler = 0;
        final zeit = DateTime.now().millisecondsSinceEpoch;
        for (final (tabelle, id, felder) in await alleZeilenAlsFelder(this)) {
          for (final e in felder.entries) {
            final a = Aenderung(
              tabelle: tabelle,
              id: id,
              feld: e.key,
              wert: e.value,
              hlc: Hlc(zeit, zaehler++, 'migration'),
            );
            await into(this.felder).insert(
              FelderCompanion.insert(
                tabelle: tabelle,
                eintrag: id,
                feld: e.key,
                wert: jsonEncode(e.value),
                hlc: a.hlc.toString(),
              ),
            );
            await into(ausgang)
                .insert(AusgangCompanion.insert(aenderung: jsonEncode(a.json)));
          }
        }
      },
      from2To3: (m, schema) async {
        // Termine aus dem Apple Kalender und Zuordnung von Hand.
        await m.createTable(schema.termine);
        await m.createIndex(schema.termineStart);
        await m.addColumn(
          schema.kalenderRegeln,
          schema.kalenderRegeln.terminId,
        );
      },
    ),
  );
}
