// Prüft alle Datenbank-Updates (PHASE-1.md, Schritt 1).
// Bei jeder neuen Schema-Version ergänzt `dart run drift_dev make-migrations`
// die Dateien in generated/; die Schleife unten prüft dann automatisch
// jeden Schritt.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:erry_data/src/datenbank.dart';
import 'package:test/test.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('Schema nach jedem Update genau wie festgehalten', () {
    const versionen = GeneratedHelper.versions;
    for (final (i, von) in versionen.indexed) {
      for (final bis in versionen.skip(i + 1)) {
        test('$von → $bis', () async {
          final schema = await verifier.schemaAt(von);
          final db = ErryDatenbank(schema.newConnection());
          await verifier.migrateAndValidate(db, bis);
          await db.close();
        });
      }
    }
  });

  test('1 → 2: bestehende Daten bleiben und kommen in den Sync', () async {
    final schema = await verifier.schemaAt(1);
    final alt = schema.rawDatabase
      ..execute(
        "INSERT INTO bereiche (id, name, reihenfolge) VALUES ('b1', 'Uni', 'a')",
      )
      ..execute(
        'INSERT INTO aufgaben (id, projekt_id, titel, notiz, reihenfolge, '
        "faellig_am) VALUES ('a1', 'p1', 'Grundriss', '', 'a', "
        "'2026-12-05T00:00:00.000')",
      );
    expect(alt, isNotNull);

    final db = ErryDatenbank(schema.newConnection());
    // Lese-Tabellen unverändert.
    expect((await db.select(db.bereiche).getSingle()).name, 'Uni');
    final a = await db.select(db.aufgaben).getSingle();
    expect(a.titel, 'Grundriss');
    expect(a.faelligAm!.isAtSameMomentAs(DateTime.utc(2026, 12, 5)), isTrue);
    // Feldspeicher und Ausgang befüllt.
    final felder = await db.select(db.felder).get();
    final titel = felder.singleWhere(
      (f) => f.eintrag == 'a1' && f.feld == 'titel',
    );
    expect(jsonDecode(titel.wert), 'Grundriss');
    final ausgang = await db.select(db.ausgang).get();
    expect(ausgang.length, felder.length);
    await db.close();
  });
}
