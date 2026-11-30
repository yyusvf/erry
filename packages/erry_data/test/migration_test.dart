import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

import 'generated_migrations/schema.dart';

/// Absicherung für Updates (PHASE-1.md, Schritt 1):
/// - das Schema der App entspricht exakt dem festgehaltenen Stand
///   (drift_schemas/erry/drift_schema_vN.json)
/// - Daten überleben Schließen und Wiederöffnen
///
/// Bei jeder Schema-Änderung: schemaVersion erhöhen, dann
/// `dart run drift_dev make-migrations` – das erzeugt die Prüfungen für
/// den Schritt von der alten zur neuen Version.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('Schema der App entspricht dem festgehaltenen Stand', () async {
    final verbindung = await verifier.startAt(1);
    final db = ErryDatenbank(verbindung);
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });

  test('Daten überleben Schließen und Wiederöffnen der Datei', () async {
    final ordner = await Directory.systemTemp.createTemp('erry_db_');
    final datei = File('${ordner.path}/erry.sqlite');
    var db = ErryDatenbank(NativeDatabase(datei));
    var daten = ErryDaten(db);
    final b = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(b.id, 'Entwerfen 3');
    await daten.neueAufgabe(p.id, 'Grundriss');
    await db.close();

    db = ErryDatenbank(NativeDatabase(datei));
    daten = ErryDaten(db);
    expect((await daten.projekte().first).single.name, 'Entwerfen 3');
    expect((await daten.aufgaben(p.id).first).single.titel, 'Grundriss');
    expect(
      await db
          .customSelect('PRAGMA user_version')
          .getSingle()
          .then((r) => r.read<int>('user_version')),
      db.schemaVersion,
    );
    await db.close();
    await ordner.delete(recursive: true);
  });

  test(
    'Seiten-Art wird als lesbarer Text gespeichert (stabil bei Updates)',
    () async {
      final db = ErryDatenbank(NativeDatabase.memory());
      final daten = ErryDaten(db);
      await daten.neueSeite('p', SeitenArt.board, 'Moodboard');
      final roh = await db.customSelect('SELECT art FROM seiten').getSingle();
      expect(roh.read<String>('art'), 'board');
      await db.close();
    },
  );
}
