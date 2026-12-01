import 'dart:io';

import 'package:drift/native.dart';
import 'package:erry_core/erry_core.dart';
import 'package:erry_data/erry_data.dart';
import 'package:test/test.dart';

/// Daten überleben Schließen und Wiederöffnen; Updates prüft
/// test/erry/migration_test.dart.
void main() {
  test('Daten überleben Schließen und Wiederöffnen der Datei', () async {
    final ordner = await Directory.systemTemp.createTemp('erry_db_');
    final datei = File('${ordner.path}/erry.sqlite');
    var db = ErryDatenbank(NativeDatabase(datei));
    var daten = await ErryDaten.oeffnen(db);
    final b = await daten.neuerBereich('Uni');
    final p = await daten.neuesProjekt(b.id, 'Entwerfen 3');
    await daten.neueAufgabe(p.id, 'Grundriss');
    await db.close();

    db = ErryDatenbank(NativeDatabase(datei));
    daten = await ErryDaten.oeffnen(db);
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
      final daten = await ErryDaten.oeffnen(db);
      await daten.neueSeite('p', SeitenArt.board, 'Moodboard');
      final roh = await db.customSelect('SELECT art FROM seiten').getSingle();
      expect(roh.read<String>('art'), 'board');
      await db.close();
    },
  );
}
