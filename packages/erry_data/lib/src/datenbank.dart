import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:erry_core/erry_core.dart';

import 'datenbank.steps.dart';
import 'sync/aenderung.dart';
import 'sync/hlc.dart';
import 'sync/motor.dart' show seitenTextMerken;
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
    Elemente,
    Standards,
    Stile,
    Eingaenge,
    Felder,
    Ausgang,
    SyncWerte,
    Fassungen,
    SeitenTexte,
  ],
  include: {'suche.drift'},
)
class ErryDatenbank extends _$ErryDatenbank {
  ErryDatenbank(super.e);

  @override
  int get schemaVersion => 11;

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
      from3To4: (m, schema) async {
        // Volltextsuche: reiner Text der Seiten, Index und Trigger anlegen,
        // dann Bestehendes eintragen.
        await m.createTable(schema.seitenTexte);
        await m.create(schema.suchindex);
        for (final t in [
          schema.sucheProjektNeu,
          schema.sucheProjektGeaendert,
          schema.sucheSeiteNeu,
          schema.sucheSeiteGeaendert,
          schema.sucheAufgabeNeu,
          schema.sucheAufgabeGeaendert,
          schema.sucheTextNeu,
          schema.sucheTextGeaendert,
        ]) {
          await m.create(t);
        }
        // Board-Elemente gibt es erst ab Schema 5.
        await suchindexNeuAufbauen(mitElementen: false, mitEingang: false);
      },
      from4To5: (m, schema) async {
        // Board-Elemente (Phase 2).
        await m.createTable(schema.elemente);
        await m.createIndex(schema.elementeSeite);
      },
      from5To6: (m, schema) async {
        // Standards für neue Board-Elemente (Phase 2, Schritt 7).
        await m.createTable(schema.standards);
      },
      from6To7: (m, schema) async {
        // Board-Texte und Dateinamen in der Suche (Phase 2, Schritt 10):
        // Seiten-Trigger neu, Element-Trigger dazu, Index neu aufbauen.
        for (final alt in ['suche_seite_neu', 'suche_seite_geaendert']) {
          await customStatement('DROP TRIGGER IF EXISTS $alt');
        }
        for (final t in [
          schema.sucheSeiteNeu,
          schema.sucheSeiteGeaendert,
          schema.sucheElementNeu,
          schema.sucheElementGeaendert,
        ]) {
          await m.create(t);
        }
        await suchindexNeuAufbauen(mitEingang: false);
      },
      from7To8: (m, schema) async {
        // Eingang (Phase 3, Schritt 3).
        await m.createTable(schema.eingaenge);
      },
      from8To9: (m, schema) async {
        // Suche findet Eingang, Link-Titel und Dateinamen (Phase 3,
        // Schritt 6): Seiten- und Element-Trigger neu, Eingang-Trigger
        // dazu, Index (samt Seiten-Texten) neu aufbauen.
        for (final alt in [
          'suche_seite_neu',
          'suche_seite_geaendert',
          'suche_element_neu',
          'suche_element_geaendert',
        ]) {
          await customStatement('DROP TRIGGER IF EXISTS $alt');
        }
        for (final t in [
          schema.sucheSeiteNeu,
          schema.sucheSeiteGeaendert,
          schema.sucheElementNeu,
          schema.sucheElementGeaendert,
          schema.sucheEingangNeu,
          schema.sucheEingangGeaendert,
        ]) {
          await m.create(t);
        }
        await suchindexNeuAufbauen();
      },
      from9To10: (m, schema) async {
        // Board v2 (Phase 4): Gruppen und Rahmen, Ebenen, benannte Stile.
        await m.addColumn(schema.elemente, schema.elemente.elternId);
        await m.addColumn(schema.elemente, schema.elemente.ebeneId);
        await m.addColumn(schema.elemente, schema.elemente.stilId);
      },
      from10To11: (m, schema) async {
        // Benannte Stile (Phase 4, Schritt 6).
        await m.createTable(schema.stile);
      },
    ),
  );

  /// Baut den Suchindex aus den Tabellen neu auf ([mitElementen]: Texte
  /// und Dateinamen der Board-Elemente zählen zu ihrer Seite;
  /// [mitEingang]: offene Einträge im Eingang, ab Schema 9).
  Future<void> suchindexNeuAufbauen({
    bool mitElementen = true,
    bool mitEingang = true,
  }) async {
    final seitenMitText = await customSelect(
      "SELECT DISTINCT eintrag FROM fassungen WHERE tabelle = 'seite'",
    ).map((r) => r.read<String>('eintrag')).get();
    for (final id in seitenMitText) {
      await seitenTextMerken(this, id);
    }
    await customStatement('DELETE FROM suchindex');
    await customStatement(
      'INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) '
      "SELECT 'projekt', id, id, name, '' FROM projekte "
      'WHERE geloescht_am IS NULL',
    );
    await customStatement(
      'INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) '
      "SELECT 'aufgabe', id, projekt_id, titel, notiz FROM aufgaben "
      'WHERE geloescht_am IS NULL',
    );
    await customStatement(
      'INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) '
      "SELECT 'seite', s.id, s.projekt_id, s.titel, "
      "coalesce((SELECT t.klartext FROM seiten_texte t WHERE t.id = s.id), '') "
      '${mitElementen ? _elementText : ''}'
      'FROM seiten s WHERE s.geloescht_am IS NULL',
    );
    if (!mitEingang) return;
    await customStatement(
      'INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) '
      "SELECT 'eingang', id, '', "
      "coalesce(nullif(json_extract(angaben, '\$.titel'), ''), inhalt), "
      "notiz || ' ' || inhalt FROM eingaenge "
      'WHERE geloescht_am IS NULL AND einsortiert_am IS NULL',
    );
  }

  static const _elementText =
      "|| coalesce((SELECT ' ' || group_concat(e.inhalt || "
      "coalesce(' ' || nullif(json_extract(e.stil, '\$.titel'), ''), ''), "
      "' ') FROM elemente e "
      'WHERE e.seite_id = s.id AND e.geloescht_am IS NULL '
      "AND e.art <> 'form' AND e.inhalt <> ''), '') ";
}
